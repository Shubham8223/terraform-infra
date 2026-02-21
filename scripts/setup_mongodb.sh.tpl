#!/usr/bin/env bash
set -e
set -x

# -----------------------------
# Validate required environment variables
# -----------------------------
: "${MONGO_ROOT_PASS:?MONGO_ROOT_PASS is required}"
: "${MONGO_DB1_PASS:?MONGO_DB1_PASS is required}"
: "${MONGO_DB2_PASS:?MONGO_DB2_PASS is required}"

# -----------------------------
# Assign variables
# -----------------------------
MONGO_ROOT_USER="fe-admin"
MONGO_ROOT_PASS="$MONGO_ROOT_PASS"

MONGO_DB1_NAME="pluto"
MONGO_DB2_NAME="survey"
MONGO_DB1_USER="pluto-ops"
MONGO_DB2_USER="survey-ops"
MONGO_DB1_PASS="$MONGO_DB1_PASS"
MONGO_DB2_PASS="$MONGO_DB2_PASS"

MOUNT_POINT="/mnt/data"
DATA_DIR="$MOUNT_POINT/mongodb"
MONGO_VERSION="6.0"

KEYFILE_DIR="/etc/mongod-key"
KEYFILE_PATH="$KEYFILE_DIR/mongodb-keyfile"


# -----------------------------
# System prerequisites
# -----------------------------
sudo sysctl -w vm.max_map_count=256000
echo "vm.max_map_count=256000" | sudo tee -a /etc/sysctl.conf > /dev/null

# -----------------------------
# User and directory setup
# -----------------------------
if ! id -u mongodb >/dev/null 2>&1; then
    sudo groupadd mongodb
    sudo useradd -r -g mongodb -s /bin/false mongodb
fi

sudo mkdir -p "$DATA_DIR"
sudo chown -R mongodb:mongodb "$DATA_DIR"
sudo chmod 700 "$DATA_DIR"

# -----------------------------
# Clean stale lock/journal files
# -----------------------------
if [ -f "$DATA_DIR/mongod.lock" ] || [ -d "$DATA_DIR/journal" ]; then
    echo "[!] Cleaning stale lock/journal files"
    sudo rm -f "$DATA_DIR/mongod.lock"
    sudo rm -rf "$DATA_DIR/journal/*"
fi

# -----------------------------
# Install MongoDB
# -----------------------------
sudo apt-get update -y
sudo apt-get install -y gnupg curl lsb-release

CODENAME=$(lsb_release -cs)
curl -fsSL "https://www.mongodb.org/static/pgp/server-${MONGO_VERSION}.asc" | sudo gpg --yes --dearmor -o /usr/share/keyrings/mongodb-server-${MONGO_VERSION}.gpg
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-${MONGO_VERSION}.gpg ] https://repo.mongodb.org/apt/ubuntu ${CODENAME}/mongodb-org/${MONGO_VERSION} multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-${MONGO_VERSION}.list

sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y mongodb-org


# -----------------------------
# Create keyFile for replica set auth
# -----------------------------
sudo mkdir -p "$KEYFILE_DIR"
if [ ! -f "$KEYFILE_PATH" ]; then
    sudo openssl rand -base64 756 > "$KEYFILE_PATH"
fi
sudo chmod 400 "$KEYFILE_PATH"
sudo chown mongodb:mongodb "$KEYFILE_PATH"

# -----------------------------
# Temporary MongoDB config (auth disabled)
# -----------------------------
sudo tee /etc/mongod.conf > /dev/null <<EOF
storage:
  dbPath: $DATA_DIR
  journal:
    enabled: true
systemLog:
  destination: file
  path: /var/log/mongodb/mongod.log
  logAppend: true
net:
  port: 27017
  bindIp: 0.0.0.0
replication:
  replSetName: "rs0"
security:
  authorization: disabled
  keyFile: $KEYFILE_PATH
EOF


# -----------------------------
# Start MongoDB
# -----------------------------
if systemctl list-unit-files | grep -q mongod.service; then
    sudo systemctl stop mongod || true
    sudo systemctl enable mongod
    sudo systemctl start mongod
else
    echo "[!] mongod.service not found, starting manually"
    sudo mongod --config /etc/mongod.conf --fork
fi

# -----------------------------
# Wait until MongoDB is ready
# -----------------------------
until mongosh --eval "db.adminCommand({ping:1})" >/dev/null 2>&1; do
    echo "[+] Waiting for MongoDB..."
    sleep 2
done

# -----------------------------
# Create root and app users
# -----------------------------
mongosh <<EOF
use admin

var rsStatus;
try { rsStatus = rs.status(); } catch (e) { rsStatus = { ok: 0 }; }
if (rsStatus.ok !== 1) { rs.initiate(); }

if (!db.getUser("$MONGO_ROOT_USER")) {
    db.createUser({
        user: "$MONGO_ROOT_USER",
        pwd: "$MONGO_ROOT_PASS",
        roles: [ { role: "root", db: "admin" } ]
    })
    print("Root user created")
} else {
    print("Root user already exists")
}

use $MONGO_DB1_NAME
if (!db.getUser("$MONGO_DB1_USER")) {
    db.createUser({
        user: "$MONGO_DB1_USER",
        pwd: "$MONGO_DB1_PASS",
        roles: [ { role: "dbOwner", db: "$MONGO_DB1_NAME" } ]
    })
    print("User $MONGO_DB1_USER created for $MONGO_DB1_NAME")
} else {
    print("User $MONGO_DB1_USER already exists")
}

use $MONGO_DB2_NAME
if (!db.getUser("$MONGO_DB2_USER")) {
    db.createUser({
        user: "$MONGO_DB2_USER",
        pwd: "$MONGO_DB2_PASS",
        roles: [ { role: "dbOwner", db: "$MONGO_DB2_NAME" } ]
    })
    print("User $MONGO_DB2_USER created for $MONGO_DB2_NAME")
} else {
    print("User $MONGO_DB2_USER already exists")
}
EOF

# -----------------------------
# Enable authentication
# -----------------------------
sudo tee /etc/mongod.conf > /dev/null <<EOF
storage:
  dbPath: $DATA_DIR
  journal:
    enabled: true
systemLog:
  destination: file
  path: /var/log/mongodb/mongod.log
  logAppend: true
net:
  port: 27017
  bindIp: 0.0.0.0
replication:
  replSetName: "rs0"
security:
  authorization: enabled
  keyFile: $KEYFILE_PATH
EOF

if systemctl list-unit-files | grep -q mongod.service; then
    sudo systemctl restart mongod
else
    sudo pkill mongod
    sudo mongod --config /etc/mongod.conf --fork
fi
 
# -----------------------------
# Verify root login
# -----------------------------
sleep 5
if mongosh -u "$MONGO_ROOT_USER" -p "$MONGO_ROOT_PASS" --authenticationDatabase admin --eval "db.adminCommand({ping:1})" >/dev/null 2>&1; then
    echo "[✓] MongoDB setup complete: root and app users created, auth enabled."
else
    echo "[✗] MongoDB login failed! Please check credentials."
    exit 1
fi
