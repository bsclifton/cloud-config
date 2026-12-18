#!/bin/bash
# Let's Encrypt certificates via certbot. Safe to re-run at any time: it only
# requests certificates that don't exist yet, then enables the matching sites.
#
# Requires DNS for each domain to point at this droplet. A domain that fails
# is skipped (its site stays disabled) without stopping the others.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# Ubuntu's certbot package is used rather than the snap: no snapd needed, and it
# gets security updates through apt. It installs certbot.timer, which runs
# `certbot renew` twice a day.
apt_get install certbot

# Reload nginx whenever a certificate is renewed.
sudo install -d /etc/letsencrypt/renewal-hooks/deploy
sudo install -m 755 /dev/stdin /etc/letsencrypt/renewal-hooks/deploy/reload-nginx <<'HOOK'
#!/bin/sh
systemctl reload nginx
HOOK

if [[ "$SKIP_CERTS" == 1 ]]; then
  warn "SKIP_CERTS=1: not requesting certificates."
  exit 0
fi

certbot_args=(--non-interactive --agree-tos --email "$CERTBOT_EMAIL")
[[ "$CERTBOT_STAGING" == 1 ]] && certbot_args+=(--staging)

failed=()
for site in $(repo_sites); do
  file="$REPO_DIR/etc/nginx/sites-available/$site"
  for cert in $(site_cert_names "$file"); do
    sudo test -e "/etc/letsencrypt/live/$cert/fullchain.pem" && continue

    domain_args=()
    for d in $(site_domains "$file"); do domain_args+=(-d "$d"); done

    log "Requesting certificate '$cert' for: $(site_domains "$file" | xargs)"
    if ! sudo certbot certonly --webroot -w /var/www/letsencrypt \
           --cert-name "$cert" "${domain_args[@]}" "${certbot_args[@]}"; then
      failed+=("$cert")
    fi
  done
done

nginx_enable_sites
nginx_reload

if (( ${#failed[@]} )); then
  warn "Could not get certificates for: ${failed[*]}. Check DNS, then re-run $0"
fi
