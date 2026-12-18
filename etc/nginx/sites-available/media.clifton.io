# A simple folder for sharing files, etc.
# HTTP->HTTPS redirects and ACME challenges are handled by the default site.

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name media.clifton.io;

    ssl_certificate     /etc/letsencrypt/live/media.clifton.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/media.clifton.io/privkey.pem;
    include snippets/tls.conf;

    access_log /var/log/nginx/media-access.log;
    error_log  /var/log/nginx/media-error.log;

    root /srv/media.clifton.io;
    include snippets/static-site.conf;
}
