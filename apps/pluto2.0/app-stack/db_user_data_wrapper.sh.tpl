#!/usr/bin/env bash
set -e

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

# -----------------------------
# Export passwords and DB names for child scripts
# -----------------------------
export MYSQL_ROOT_PASS="${mysql_root_pass}"
export MYSQL_PLUTO_OPS_PASS="${mysql_pluto_ops_pass}"
export MYSQL_DB_NAME="${mysql_db_name}"

export MONGO_ROOT_PASS="${mongo_root_pass}"
export MONGO_DB1_PASS="${mongo_db1_pass}"
export MONGO_DB2_PASS="${mongo_db2_pass}"
# -----------------------------
# EBS Setup
# -----------------------------
log "Setting up EBS..."
cat <<'EOF' > /tmp/setup_ebs.sh
${ebs_script}
EOF
bash /tmp/setup_ebs.sh

# -----------------------------
# CloudWatch Agent Setup
# -----------------------------
log "Setting up CloudWatch Agent..."
cat <<'EOF' > /tmp/setup_cloudwatch.sh
${cloudwatch_script}
EOF
bash /tmp/setup_cloudwatch.sh

# -----------------------------
# MySQL Setup
# -----------------------------
log "Setting up MySQL..."
cat <<'EOF' > /tmp/setup_mysql.sh
${mysql_script}
EOF
bash /tmp/setup_mysql.sh

# -----------------------------
# MongoDB Setup 
# -----------------------------
log "Setting up MongoDB..."
cat <<'MONGO_EOF' > /tmp/setup_mongodb.sh
${mongodb_script}
MONGO_EOF
bash /tmp/setup_mongodb.sh

log "All setup scripts executed successfully!"
