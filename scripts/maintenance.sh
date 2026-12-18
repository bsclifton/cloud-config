#!/bin/bash
# Routine updates. Security updates are also applied daily by unattended-upgrades.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

apt_get update
apt_get upgrade
apt_get autoremove
if [[ -f /var/run/reboot-required ]]; then
  warn "A reboot is required: $(tr '\n' ' ' < /var/run/reboot-required.pkgs 2>/dev/null)"
fi
