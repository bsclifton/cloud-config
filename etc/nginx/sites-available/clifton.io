# clifton.io: https://github.com/bsclifton/clifton.io
# HTTP->HTTPS redirects and ACME challenges are handled by the default site.
# TLS config originally from the Mozilla SSL Configuration Generator; check the
# result with https://www.ssllabs.com/ssltest/analyze.html?d=clifton.io

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name www.clifton.io;

    ssl_certificate     /etc/letsencrypt/live/clifton.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/clifton.io/privkey.pem;
    include snippets/tls.conf;

    return 301 https://clifton.io$request_uri;
}

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name clifton.io;

    ssl_certificate     /etc/letsencrypt/live/clifton.io/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/clifton.io/privkey.pem;
    include snippets/tls.conf;

    access_log /var/log/nginx/main-access.log;
    error_log  /var/log/nginx/main-error.log;

    root /srv/clifton.io;
    include snippets/static-site.conf;

    # No PHP on the site currently. If that changes:
    #location ~ \.php$ {
    #    include snippets/fastcgi-php.conf;
    #    fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    #}
}
