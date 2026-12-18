# Some Mercedes-Benz specific content that I've curated: https://github.com/bsclifton/mb.clifton.io
# HTTP->HTTPS redirects and ACME challenges are handled by the default site.

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name mb.clifton.io;

    ssl_certificate     /etc/letsencrypt/live/mb.clifton.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/mb.clifton.io/privkey.pem;
    include snippets/tls.conf;

    access_log /var/log/nginx/mb-access.log;
    error_log  /var/log/nginx/mb-error.log;

    root /srv/mb;
    include snippets/static-site.conf;
}
