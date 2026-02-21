#!/bin/bash
# -----------------------------
# Variables
# -----------------------------
DEVICE="/dev/nvme1n1"
MOUNT_POINT="/mnt/data"

# -----------------------------
# Wait for the device to appear
# -----------------------------
while [ ! -e $DEVICE ]; do
    sleep 1
done

# -----------------------------
# Check filesystem type (do NOT format if exists)
# -----------------------------
FS_TYPE=$(blkid -o value -s TYPE $DEVICE)
if [ -z "$FS_TYPE" ]; then
    echo "Device $DEVICE is unformatted, creating ext4 filesystem..."
    mkfs -t ext4 $DEVICE
else
    echo "Device $DEVICE already has filesystem type $FS_TYPE, skipping format."
fi

# -----------------------------
# Create mount point
# -----------------------------
mkdir -p $MOUNT_POINT

# -----------------------------
# Mount the volume
# -----------------------------
mountpoint -q $MOUNT_POINT
if [ $? -ne 0 ]; then
    mount $DEVICE $MOUNT_POINT
    echo "Mounted $DEVICE at $MOUNT_POINT"
else
    echo "$MOUNT_POINT is already mounted"
fi

# -----------------------------
# Persist in /etc/fstab using UUID (avoid duplicates)
# -----------------------------
UUID=$(blkid -s UUID -o value $DEVICE)
grep -q $UUID /etc/fstab || echo "UUID=$UUID $MOUNT_POINT ext4 defaults,nofail 0 2" >> /etc/fstab

# -----------------------------
# Set ownership and permissions
# -----------------------------
chown ubuntu:ubuntu $MOUNT_POINT
chmod 755 $MOUNT_POINT

# -----------------------------
# Verify
# -----------------------------
df -h $MOUNT_POINT
