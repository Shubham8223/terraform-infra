#!/usr/bin/env bash
set -e
set -x

# -----------------------------
# Validate required environment variables
# -----------------------------
: "${MYSQL_ROOT_USER:?MYSQL_ROOT_USER is required}"   # added
: "${MYSQL_ROOT_PASS:?MYSQL_ROOT_PASS is required}"
: "${MYSQL_DB_NAME:?MYSQL_DB_NAME is required}"
: "${REMOTE_MYSQL_HOST:?REMOTE_MYSQL_HOST is required}"
: "${REMOTE_MYSQL_USER:?REMOTE_MYSQL_USER is required}"
: "${REMOTE_MYSQL_PASS:?REMOTE_MYSQL_PASS is required}"

# -----------------------------
# Install mysqldump/mysql client if not installed
# -----------------------------
if ! command -v mysqldump >/dev/null 2>&1; then
    echo "[+] mysqldump not found. Installing mysql-client..."
    sudo apt-get update -y
    sudo apt-get install -y mysql-client
fi

if ! command -v mysql >/dev/null 2>&1; then
    echo "[+] mysql client not found. Installing mysql-client..."
    sudo apt-get update -y
    sudo apt-get install -y mysql-client
fi

# -----------------------------
# Assign variables
# -----------------------------
DB_NAME="$MYSQL_DB_NAME"
DUMP_FILE="/tmp/${DB_NAME}_dump.sql"

# -----------------------------
# Dump database from remote MySQL
# -----------------------------
echo "[+] Dumping remote database $DB_NAME from $REMOTE_MYSQL_HOST..."
mysqldump -h "$REMOTE_MYSQL_HOST" -u "$REMOTE_MYSQL_USER" -p"$REMOTE_MYSQL_PASS" "$DB_NAME" > "$DUMP_FILE"

if [ ! -s "$DUMP_FILE" ]; then
    echo "[!] Dump failed or database is empty. Exiting."
    exit 1
fi

# -----------------------------
# Restore dump to local MySQL as root user
# -----------------------------
echo "[+] Restoring database $DB_NAME locally as $MYSQL_ROOT_USER..."
mysql -u "$MYSQL_ROOT_USER" -p"$MYSQL_ROOT_PASS" -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;"
mysql -u "$MYSQL_ROOT_USER" -p"$MYSQL_ROOT_PASS" "$DB_NAME" < "$DUMP_FILE"

# -----------------------------
# Delete the temporary dump file
# -----------------------------
rm -f "$DUMP_FILE"
echo "[✓] Database $DB_NAME restored successfully and temporary dump file deleted!"
