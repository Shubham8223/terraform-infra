#!/usr/bin/env bash
set -e
set -x

# -----------------------------
# Validate required environment variables
# -----------------------------
: "${MYSQL_ROOT_PASS:?MYSQL_ROOT_PASS is required}"
: "${MYSQL_PLUTO_OPS_PASS:?MYSQL_PLUTO_OPS_PASS is required}"
: "${MYSQL_DB_NAME:?MYSQL_DB_NAME is required}"

# -----------------------------
# Assign variables
# -----------------------------
MYSQL_ROOT_USER="fe-admin"

MOUNT_POINT="/mnt/data"
DATA_DIR="$MOUNT_POINT/mysql"
CONFIG_FILE="/etc/mysql/mysql.conf.d/mysqld.cnf"

# -----------------------------
# Install MySQL server and client
# -----------------------------
sudo apt-get update -y
sudo apt-get install -y mysql-server mysql-client

sudo systemctl enable mysql
sudo systemctl stop mysql

# -----------------------------
# Prepare MySQL data directory
# -----------------------------
sudo mkdir -p "$DATA_DIR"
sudo chown -R mysql:mysql "$DATA_DIR"
sudo chmod 700 "$DATA_DIR"

# -----------------------------
# Update MySQL config for custom data directory and remote access
# -----------------------------
sudo sed -i -E "s|^[[:space:]]*#?[[:space:]]*datadir[[:space:]]*=.*|datadir = $DATA_DIR|" "$CONFIG_FILE"
sudo sed -i "s/^bind-address\s*=.*/bind-address = 0.0.0.0/" "$CONFIG_FILE"

# -----------------------------
# Fix AppArmor for new data directory
# -----------------------------
APPARMOR_PROFILE="/etc/apparmor.d/usr.sbin.mysqld"
if [ -f "$APPARMOR_PROFILE" ]; then
    sudo cp "$APPARMOR_PROFILE" "${APPARMOR_PROFILE}.bak"
    sudo sed -i "s|/var/lib/mysql|$DATA_DIR|g" "$APPARMOR_PROFILE"
    sudo apparmor_parser -r "$APPARMOR_PROFILE"
fi

# -----------------------------
# Initialize MySQL if directory is empty
# -----------------------------
if [ -z "$(ls -A "$DATA_DIR")" ]; then
    sudo mysqld --initialize-insecure --user=mysql --datadir="$DATA_DIR"
fi

# -----------------------------
# Start MySQL
# -----------------------------
sudo systemctl start mysql

# -----------------------------
# Wait until MySQL is ready
# -----------------------------
SECONDS=0
until sudo mysqladmin ping >/dev/null 2>&1; do
    echo "[+] Waiting for MySQL..."
    sleep 2
    if [ $SECONDS -gt 60 ]; then
        echo "[✗] MySQL did not start within 60s!"
        exit 1
    fi
done

# -----------------------------
# Create database and users if fresh setup
# -----------------------------
DB_EXISTS=$(mysql -u fe-admin -p"$MYSQL_ROOT_PASS" -sNe \
  "SHOW DATABASES LIKE '${MYSQL_DB_NAME}';" 2>/dev/null || echo "")

if [ -z "$DB_EXISTS" ]; then
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "CREATE DATABASE \`${MYSQL_DB_NAME}\`;"

    # Application user
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "CREATE USER IF NOT EXISTS 'pluto-ops'@'localhost' IDENTIFIED BY '${MYSQL_PLUTO_OPS_PASS}';"
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "CREATE USER IF NOT EXISTS 'pluto-ops'@'%' IDENTIFIED BY '${MYSQL_PLUTO_OPS_PASS}';"

    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "GRANT SELECT, INSERT, UPDATE, DELETE ON \`${MYSQL_DB_NAME}\`.* TO 'pluto-ops'@'localhost';"
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "GRANT SELECT, INSERT, UPDATE, DELETE ON \`${MYSQL_DB_NAME}\`.* TO 'pluto-ops'@'%';"

    # Admin user
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "CREATE USER IF NOT EXISTS 'fe-admin'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASS}';"
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "CREATE USER IF NOT EXISTS 'fe-admin'@'%' IDENTIFIED BY '${MYSQL_ROOT_PASS}';"

    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "GRANT ALL PRIVILEGES ON *.* TO 'fe-admin'@'localhost' WITH GRANT OPTION;"
    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" \
      -e "GRANT ALL PRIVILEGES ON *.* TO 'fe-admin'@'%' WITH GRANT OPTION;"

    mysql -u fe-admin -p"$MYSQL_ROOT_PASS" -e "FLUSH PRIVILEGES;"
else
    echo "[+] Database already exists, skipping creation"
fi

# -----------------------------
# Verify fe-admin login
# -----------------------------
if mysql -u fe-admin -p"$MYSQL_ROOT_PASS" -e "SELECT 1" >/dev/null 2>&1; then
    echo "[✓] MySQL setup complete — fe-admin and app users ready, data at $DATA_DIR"
else
    echo "[✗] MySQL login as fe-admin failed! Check configuration."
    exit 1
fi
