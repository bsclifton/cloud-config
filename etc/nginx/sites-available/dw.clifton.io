# A JavaScript version of Dragon Warrior (NES): https://github.com/bsclifton/DragonWarriorJS
# HTTP->HTTPS redirects and ACME challenges are handled by the default site.

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name dw.clifton.io;

    ssl_certificate     /etc/letsencrypt/live/dw.clifton.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/dw.clifton.io/privkey.pem;
    include snippets/tls.conf;

    access_log /var/log/nginx/dw-access.log;
    error_log  /var/log/nginx/dw-error.log;

    root /srv/dw;
    include snippets/static-site.conf;
}
