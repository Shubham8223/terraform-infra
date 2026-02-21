#!/bin/bash
set -e

# -----------------------------
# Install Amazon CloudWatch Agent
# -----------------------------
echo "Installing Amazon CloudWatch Agent..."
sudo apt-get update -y

# -----------------------------
# Download the latest CloudWatch Agent package from AWS
# -----------------------------
curl -sS https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb \
  -o /tmp/amazon-cloudwatch-agent.deb

# -----------------------------
# Install the downloaded package
# -----------------------------
sudo dpkg -i /tmp/amazon-cloudwatch-agent.deb

# -----------------------------
# Create configuration directory (if missing)
# -----------------------------
sudo mkdir -p /opt/aws/amazon-cloudwatch-agent/bin

# -----------------------------
# Write CloudWatch Agent configuration
# -----------------------------
sudo tee /opt/aws/amazon-cloudwatch-agent/bin/config.json > /dev/null <<'EOT'
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "metrics": {
    "metrics_collected": {
      "cpu": {
        "measurement": ["cpu_usage_idle", "cpu_usage_iowait", "cpu_usage_user", "cpu_usage_system"]
      },
      "mem": {
        "measurement": ["mem_used_percent", "mem_available_percent"]
      },
      "disk": {
        "measurement": ["used_percent"],
        "resources": ["*"]
      }
    }
  }
}
EOT

# -----------------------------
# Start and enable CloudWatch Agent
# -----------------------------
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json \
  -s

# -----------------------------
# Verification and Logs
# -----------------------------
echo "✅ CloudWatch Agent installed and started successfully."
echo "To verify status, run: sudo systemctl status amazon-cloudwatch-agent"
echo "Logs available at: /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log"
