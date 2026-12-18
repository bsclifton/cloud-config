#!/bin/bash
# nginx configuration. Sites whose certificates don't exist yet are left
# disabled; install_certbot.sh requests them and then enables those sites.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# Keep the distro's original default site once, for reference.
if [[ ! -e /etc/nginx/sites-available/default.dist ]]; then
  sudo cp /etc/nginx/sites-available/default /etc/nginx/sites-available/default.dist
fi

# Config files installed by older versions of this repo (sites now live in sites-available/).
for old in clifton-dev clifton-es clifton-io clifton-me dw-clifton.io mb-clifton.io media-clifton-io w126-net; do
  sudo rm -f "/etc/nginx/conf.d/$old.conf"
done

sudo install -m 644 "$REPO_DIR"/etc/nginx/conf.d/*.conf      /etc/nginx/conf.d/
sudo install -m 644 "$REPO_DIR"/etc/nginx/snippets/*.conf    /etc/nginx/snippets/
sudo install -m 644 "$REPO_DIR"/etc/nginx/sites-available/*  /etc/nginx/sites-available/

# Webroot for Let's Encrypt HTTP-01 challenges (see sites-available/default).
sudo install -d -m 755 /var/www/letsencrypt

nginx_enable_sites
nginx_reload
