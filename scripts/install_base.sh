#!/bin/bash
# System packages.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

apt_get update
apt_get upgrade

packages=(
  # general tools
  ca-certificates curl git vim zip unzip cowsay
  # web server
  nginx
  # security: firewall and automatic security updates
  ufw unattended-upgrades
  # needed to compile Ruby with ruby-build
  # https://github.com/rbenv/ruby-build/wiki#ubuntudebianmint
  build-essential libssl-dev libyaml-dev libreadline-dev zlib1g-dev libffi-dev libgmp-dev
)
apt_get install "${packages[@]}"

# Turn on daily unattended security upgrades (writes /etc/apt/apt.conf.d/20auto-upgrades).
echo 'unattended-upgrades unattended-upgrades/enable_auto_updates boolean true' | sudo debconf-set-selections
sudo dpkg-reconfigure -f noninteractive unattended-upgrades

# Use full vim (vim.basic) everywhere: vi, vim, view, ex, the system `editor`
# (used by visudo, sudoedit, git, ...), etc.
#
# vim-tiny stays installed: the ubuntu-minimal metapackage depends on it, and
# removing it would remove ubuntu-minimal too. It's just never used.
for name in vi vim view ex rview rvim vimdiff editor; do
  if update-alternatives --list "$name" 2>/dev/null | grep -qx /usr/bin/vim.basic; then
    sudo update-alternatives --set "$name" /usr/bin/vim.basic
  fi
done
# sensible-editor (crontab -e, etc.) asks which editor to use on first run
# unless this is set; answer it for this user and for root.
echo 'SELECTED_EDITOR="/usr/bin/vim.basic"' > ~/.selected_editor
echo 'SELECTED_EDITOR="/usr/bin/vim.basic"' | sudo tee /root/.selected_editor >/dev/null

# Remove nano.
if is_installed nano; then
  apt_get remove nano
fi
apt_get autoremove
