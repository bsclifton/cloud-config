#!/bin/bash
# Configure a fresh Ubuntu 24.04 droplet. Safe to re-run. See README.md.
#-------------------------------------------------------------
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
require_non_root

# Ask for the sudo password once, up front.
sudo -v

for step in \
  install_base \
  install_ssh \
  install_dotfiles \
  install_ruby \
  install_nodejs \
  install_nginx \
  install_certbot \
  install_firewall
do
  log "Running scripts/$step.sh"
  bash "$REPO_DIR/scripts/$step.sh"
done

log "Finished automated installation at $(date)"
echo "Log out and back in (or run: exec bash -l) to pick up rbenv/nvm in your shell."
echo
/usr/games/cowsay "Please add the below public key to your GitHub profile:" 2>/dev/null || true
echo "#-------------------------------------------------------------"
cat ~/.ssh/id_ed25519.pub
echo "#-------------------------------------------------------------"
