#!/bin/bash
# Create self-signed stand-ins for every certificate the nginx sites reference,
# at the paths certbot would use, so the full config can be tested offline.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

for site in $(repo_sites); do
  file="$REPO_DIR/etc/nginx/sites-available/$site"
  for cert in $(site_cert_names "$file"); do
    dir="/etc/letsencrypt/live/$cert"
    san=$(site_domains "$file" | sed 's/^/DNS:/' | paste -sd,)
    sudo mkdir -p "$dir"
    sudo openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
      -days 2 -subj "/CN=$cert" -addext "subjectAltName=$san" \
      -keyout "$dir/privkey.pem" -out "$dir/fullchain.pem" 2>/dev/null
    echo "fake cert $cert: $san"
  done
done
