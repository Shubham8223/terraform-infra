#!/bin/bash
set -eux

# -----------------------------
# Update System
# -----------------------------
apt-get update -y
apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    software-properties-common \
    gnupg \
    lsb-release

# -----------------------------
# Add Docker GPG Key + Repo
# -----------------------------
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  > /etc/apt/sources.list.d/docker.list

# -----------------------------
# Install Docker Engine
# -----------------------------
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io

systemctl enable docker
systemctl start docker

# -----------------------------
# Add ubuntu user to docker group
# -----------------------------
usermod -aG docker ubuntu || true

# -----------------------------
# Install Docker Compose v2
# -----------------------------
DOCKER_COMPOSE_VERSION="v2.26.0"
curl -L \
  "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" \
  -o /usr/local/bin/docker-compose

chmod +x /usr/local/bin/docker-compose

# -----------------------------
# Verify
# -----------------------------
docker --version || true
docker-compose --version || true

echo "[✓] Docker & Docker Compose installed successfully"
