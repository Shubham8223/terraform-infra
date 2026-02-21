#!/usr/bin/env bash
set -e

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

# -----------------------------
# Export passwords and DB names for child scripts
# -----------------------------
export REDIS_QUEUE_PASS="${redis_queue_pass}"
export REDIS_CACHE_PASS="${redis_cache_pass}"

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
# Redis Setup
# -----------------------------
log "Setting up MySQL..."
cat <<'EOF' > /tmp/setup_redis.sh
${redis_script}
EOF
bash /tmp/setup_redis.sh
