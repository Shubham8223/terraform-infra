#!/bin/bash
set -eux

# -----------------------------
# Validate required environment variables
# -----------------------------
: "${REDIS_CACHE_PASS:?REDIS_CACHE_PASS is required}"
: "${REDIS_QUEUE_PASS:?REDIS_QUEUE_PASS is required}"
echo "[+] Redis passwords validated."

# -----------------------------
# Paths and configuration variables
# -----------------------------
MOUNT_POINT="/mnt/data"
CACHE_DIR="$MOUNT_POINT/cache"
QUEUE_DIR="$MOUNT_POINT/queue"
CACHE_CONF="/etc/redis/redis-cache.conf"
QUEUE_CONF="/etc/redis/redis-queue.conf"
CACHE_SERVICE="/etc/systemd/system/redis-cache.service"
QUEUE_SERVICE="/etc/systemd/system/redis-queue.service"
CACHE_LOG="$CACHE_DIR/redis-cache.log"
QUEUE_LOG="$QUEUE_DIR/redis-queue.log"

# -----------------------------
# Install Redis
# -----------------------------
echo "[+] Installing Redis..."
apt-get update -y
apt-get install -y redis-server

# -----------------------------
# Prepare data directories for Redis instances
# -----------------------------
echo "[+] Preparing directories at $MOUNT_POINT..."
mkdir -p "$CACHE_DIR"
mkdir -p "$QUEUE_DIR"
chown -R redis:redis "$MOUNT_POINT"
chmod -R 770 "$MOUNT_POINT"

# -----------------------------
# Ensure Redis can write log files
# -----------------------------
touch "$CACHE_LOG" "$QUEUE_LOG"
chown redis:redis "$CACHE_LOG" "$QUEUE_LOG"
chmod 640 "$CACHE_LOG" "$QUEUE_LOG"

# -----------------------------
# Check for existing data files (queue only)
# -----------------------------
if [ -f "$QUEUE_DIR/appendonly.aof" ] || [ -f "$QUEUE_DIR/dump.rdb" ]; then
  echo "[✓] Existing Redis queue data detected — will restore automatically."
else
  echo "[!] No existing Redis queue data found — fresh start."
fi

# -----------------------------
# Create Redis configuration for CACHE instance (no persistence)
# -----------------------------
echo "[+] Creating $CACHE_CONF..."
cat >"$CACHE_CONF" <<CACHECONF
bind 0.0.0.0
port 6380
requirepass $REDIS_CACHE_PASS
save ""
appendonly no
dir $CACHE_DIR
maxmemory 256mb
maxmemory-policy allkeys-lru
maxclients 5000
loglevel notice
logfile $CACHE_LOG
protected-mode no
databases 4
CACHECONF

# -----------------------------
# Create Redis configuration for QUEUE instance (with persistence)
# -----------------------------
echo "[+] Creating $QUEUE_CONF..."
cat >"$QUEUE_CONF" <<QUEUECONF
bind 0.0.0.0
port 6381
requirepass $REDIS_QUEUE_PASS
save 900 1
save 300 10
save 60 10000
dir $QUEUE_DIR
dbfilename dump.rdb
appendonly yes
appendfilename "appendonly.aof"
maxmemory 512mb
maxmemory-policy noeviction
maxclients 10000
loglevel notice
logfile $QUEUE_LOG
protected-mode no
databases 16
QUEUECONF

# -----------------------------
# Create systemd service for CACHE instance
# -----------------------------
echo "[+] Creating $CACHE_SERVICE..."
cat >"$CACHE_SERVICE" <<CACHEUNIT
[Unit]
Description=Redis Cache Instance (port 6380)
After=network.target

[Service]
User=redis
Group=redis
ExecStart=/usr/bin/redis-server $CACHE_CONF
ExecStop=/usr/bin/redis-cli -p 6380 -a $REDIS_CACHE_PASS shutdown
Restart=always

[Install]
WantedBy=multi-user.target
CACHEUNIT

# -----------------------------
# Create systemd service for QUEUE instance
# -----------------------------
echo "[+] Creating $QUEUE_SERVICE..."
cat >"$QUEUE_SERVICE" <<QUEUEUNIT
[Unit]
Description=Redis Queue Instance (port 6381)
After=network.target

[Service]
User=redis
Group=redis
ExecStart=/usr/bin/redis-server $QUEUE_CONF
ExecStop=/usr/bin/redis-cli -p 6381 -a $REDIS_QUEUE_PASS shutdown
Restart=always

[Install]
WantedBy=multi-user.target
QUEUEUNIT

# -----------------------------
# Reload systemd and enable both Redis services
# -----------------------------
echo "[+] Enabling Redis services..."
systemctl daemon-reload
systemctl enable redis-cache
systemctl enable redis-queue
systemctl start redis-cache
systemctl start redis-queue

# -----------------------------
# Verify both services are active
# -----------------------------
echo "[+] Checking Redis service status..."
systemctl is-active redis-cache && echo "[✓] redis-cache is running on port 6380"
systemctl is-active redis-queue && echo "[✓] redis-queue is running on port 6381"

echo "[✓] Redis setup completed successfully!"
