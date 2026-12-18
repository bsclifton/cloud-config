# Shared helpers, sourced by every script in scripts/. Not meant to be run directly.
# shellcheck shell=bash

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export REPO_DIR
# shellcheck source=../config.sh
source "$REPO_DIR/config.sh"

# Keep apt (and needrestart) from stopping to ask questions.
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a

log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mWARNING: %s\033[0m\n' "$*" >&2; }
die()  { printf '\033[1;31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }

# The scripts set things up for the invoking user (keys, dotfiles, rbenv, nvm)
# and use sudo for system changes. Running as root would put the SSH keys in
# /root, and then disable root login: a lockout.
require_non_root() {
  if [[ $EUID -eq 0 && "${CLOUD_CONFIG_ALLOW_ROOT:-0}" != 1 ]]; then
    die "Run this as your regular sudo user, not root (see README)."
  fi
}

apt_get() {
  sudo --preserve-env=DEBIAN_FRONTEND,NEEDRESTART_MODE \
    apt-get -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold "$@"
}

# True when a package is installed (not merely present as leftover config files).
is_installed() { [[ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" == "install ok installed" ]]; }

# True when systemd is managing this machine (false in a container/chroot test).
has_systemd() { [[ -d /run/systemd/system ]]; }

# ---------------------------------------------------------------------------
# nginx site helpers
#
# Each file in etc/nginx/sites-available/ is one site. A site that serves TLS
# references its certificate as /etc/letsencrypt/live/<cert-name>/..., and every
# server_name in the file is a domain on that certificate.
# ---------------------------------------------------------------------------

# Site files that ship with this repo (names only).
repo_sites() {
  local f
  for f in "$REPO_DIR"/etc/nginx/sites-available/*; do basename "$f"; done
}

# Certificate names referenced by a site file (zero or one, normally).
site_cert_names() {
  sed -nE 's#^[[:space:]]*ssl_certificate[[:space:]]+/etc/letsencrypt/live/([^/]+)/.*#\1#p' "$1" | sort -u
}

# All server_name values in a site file.
site_domains() {
  sed -nE 's/^[[:space:]]*server_name[[:space:]]+([^;]+);.*/\1/p' "$1" \
    | tr -s '[:space:]' '\n' | awk 'NF && $0 != "_"' | sort -u
}

# Enable every repo site whose certificates exist; disable the rest so that
# nginx can always start (a missing cert file makes `nginx -t` fail).
nginx_enable_sites() {
  local site cert missing
  for site in $(repo_sites); do
    missing=""
    for cert in $(site_cert_names "$REPO_DIR/etc/nginx/sites-available/$site"); do
      sudo test -e "/etc/letsencrypt/live/$cert/fullchain.pem" || missing+=" $cert"
    done
    if [[ -z "$missing" ]]; then
      sudo ln -sfn "/etc/nginx/sites-available/$site" "/etc/nginx/sites-enabled/$site"
    else
      sudo rm -f "/etc/nginx/sites-enabled/$site"
      warn "Site '$site' left disabled: no certificate yet for:$missing"
    fi
  done
}

nginx_reload() {
  sudo nginx -t
  if has_systemd; then
    if systemctl is-active --quiet nginx; then sudo systemctl reload nginx; else sudo systemctl start nginx; fi
  elif sudo test -s /run/nginx.pid; then
    sudo nginx -s reload
  else
    warn "systemd not running; not (re)starting nginx."
  fi
}
