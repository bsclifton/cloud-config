# clifton.es redirects to clifton.io.
# HTTP->HTTPS redirects and ACME challenges are handled by the default site.

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name clifton.es;

    ssl_certificate     /etc/letsencrypt/live/clifton.es/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/clifton.es/privkey.pem;
    include snippets/tls.conf;

    access_log /var/log/nginx/clifton-es-access.log;
    error_log  /var/log/nginx/clifton-es-error.log;

    return 301 https://clifton.io/;
}
