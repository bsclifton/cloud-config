#!/bin/bash
# Firewall: allow only SSH and HTTP/HTTPS in.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

if ! has_systemd; then
  warn "systemd not running (container?); skipping firewall."
  exit 0
fi

sudo ufw allow OpenSSH       # added before enabling, so the current session survives
sudo ufw allow 'Nginx Full'  # 80 + 443
sudo ufw --force enable
sudo ufw status verbose
