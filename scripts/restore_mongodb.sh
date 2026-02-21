#!/usr/bin/env bash
set -e

# -----------------------------
# Validate required environment variables
# -----------------------------
: "${MONGO_ROOT_USER:?MONGO_ROOT_USER is required}"   
: "${MONGO_ROOT_PASS:?MONGO_ROOT_PASS is required}"
: "${MONGO_DB_NAME:?MONGO_DB_NAME is required}"
: "${REMOTE_MONGO_HOST:?REMOTE_MONGO_HOST is required}"
: "${REMOTE_MONGO_USER:?REMOTE_MONGO_USER is required}"
: "${REMOTE_MONGO_PASS:?REMOTE_MONGO_PASS is required}"

# -----------------------------
# Install mongodump and mongorestore if missing
# -----------------------------
if ! command -v mongodump >/dev/null 2>&1 || ! command -v mongorestore >/dev/null 2>&1; then
    echo "[+] mongodump/mongorestore not found, installing MongoDB tools..."
    sudo apt-get update -y
    sudo apt-get install -y gnupg curl lsb-release
    CODENAME=$(lsb_release -cs)
    MONGO_VERSION="6.0"
    curl -fsSL "https://www.mongodb.org/static/pgp/server-${MONGO_VERSION}.asc" | sudo gpg --yes --dearmor -o /usr/share/keyrings/mongodb-server-${MONGO_VERSION}.gpg
    echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-${MONGO_VERSION}.gpg ] https://repo.mongodb.org/apt/ubuntu ${CODENAME}/mongodb-org/${MONGO_VERSION} multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-${MONGO_VERSION}.list
    sudo apt-get update -y
    sudo apt-get install -y mongodb-database-tools
fi

# -----------------------------
# Assign variables
# -----------------------------
DB_NAME="$MONGO_DB_NAME"
DUMP_DIR="/tmp/${DB_NAME}_dump"

# -----------------------------
# Dump database from remote MongoDB
# -----------------------------
echo "[+] Dumping remote MongoDB database $DB_NAME from $REMOTE_MONGO_HOST..."
mongodump --host "$REMOTE_MONGO_HOST" --username "$REMOTE_MONGO_USER" --password "$REMOTE_MONGO_PASS" --authenticationDatabase "admin" --db "$DB_NAME" --out "$DUMP_DIR"

if [ ! -d "$DUMP_DIR/$DB_NAME" ]; then
    echo "[!] Dump failed or database is empty. Exiting."
    exit 1
fi

# -----------------------------
# Restore dump to local MongoDB as root user
# -----------------------------
echo "[+] Restoring database $DB_NAME locally as $MONGO_ROOT_USER..."
mongorestore --username "$MONGO_ROOT_USER" --password "$MONGO_ROOT_PASS" --authenticationDatabase "admin" --db "$DB_NAME" "$DUMP_DIR/$DB_NAME" --drop

# -----------------------------
# Delete the temporary dump directory
# -----------------------------
rm -rf "$DUMP_DIR"
echo "[✓] MongoDB database $DB_NAME restored successfully and temporary dump deleted!"
