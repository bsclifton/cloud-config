#!/bin/bash
# SSH: a key for GitHub, authorized keys from ./keys, and sshd hardening.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

install -d -m 700 ~/.ssh

# New key for use with GitHub (the public key is printed at the end of install.sh).
if [[ ! -f ~/.ssh/id_ed25519 ]]; then
  ssh-keygen -t ed25519 -C "$(whoami)@$(hostname)" -N "" -f ~/.ssh/id_ed25519
fi

# Authorized users: every public key in ./keys.
cat "$REPO_DIR"/keys/* > ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
ssh-keygen -l -f ~/.ssh/authorized_keys >/dev/null \
  || die "~/.ssh/authorized_keys has no valid keys; refusing to disable password login."

# Harden sshd with a drop-in instead of editing sshd_config in place.
sudo install -m 644 "$REPO_DIR/etc/ssh/sshd_config.d/00-hardening.conf" /etc/ssh/sshd_config.d/
# Validate before restarting, so a typo can't lock us out. (sshd -t needs
# /run/sshd, which may not exist yet: Ubuntu 24.04 starts sshd on demand.)
sudo install -d -m 755 /run/sshd
sudo sshd -t
if has_systemd; then
  sudo systemctl restart ssh
else
  warn "systemd not running; not restarting sshd."
fi
