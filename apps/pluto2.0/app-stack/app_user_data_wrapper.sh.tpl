#!/usr/bin/env bash
set -e

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

# -----------------------------
# Export passwords and DB names for child scripts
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
# Docker Setup
# -----------------------------
log "Setting up Docker..."
cat <<'EOF' > /tmp/setup_docker.sh
${docker_script}
EOF
bash /tmp/setup_docker.sh
