#!/bin/bash
# Checks the state of a machine after install.sh (run after test/fake-certs.sh,
# so that every site is enabled). Exits non-zero if any check fails.
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
set +e  # keep going after a failed check, and report them all

failures=0
pass() { printf '  \033[32mok\033[0m   %s\n' "$1"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; [[ -n "${2:-}" ]] && printf '       %s\n' "$2"; failures=$((failures + 1)); }
# check "description" command...   passes when the command exits 0
check() { local d=$1; shift; local out; if out=$("$@" 2>&1); then pass "$d"; else fail "$d" "$(tail -3 <<<"$out")"; fi; }
# check_eq "description" expected actual
check_eq() { if [[ "$2" == "$3" ]]; then pass "$1"; else fail "$1" "expected '$2', got '$3'"; fi; }

section() { printf '\n\033[1m%s\033[0m\n' "$1"; }

# ---------------------------------------------------------------------------
section "Packages"
for p in nginx certbot ufw unattended-upgrades vim libyaml-dev; do
  check "$p installed" is_installed "$p"
done
if is_installed nano; then fail "nano removed"; else pass "nano removed"; fi
check "vim-tiny kept" is_installed vim-tiny
check "ubuntu-minimal kept" is_installed ubuntu-minimal
check "unattended upgrades enabled" grep -q 'Unattended-Upgrade "1"' /etc/apt/apt.conf.d/20auto-upgrades

# ---------------------------------------------------------------------------
section "Editor (full vim everywhere)"
for c in vi vim view ex editor; do
  check_eq "$c runs vim.basic" /usr/bin/vim.basic "$(readlink -f "$(command -v "$c")")"
done
check "vi is full vim (+syntax)" bash -c 'vi --version | grep -q "+syntax"'
check_eq "sensible-editor choice preset" 'SELECTED_EDITOR="/usr/bin/vim.basic"' "$(cat ~/.selected_editor)"
check_eq "sensible-editor choice preset (root)" 'SELECTED_EDITOR="/usr/bin/vim.basic"' "$(sudo cat /root/.selected_editor)"

# ---------------------------------------------------------------------------
section "SSH"
check_eq "~/.ssh is 700" 700 "$(stat -c %a ~/.ssh)"
check_eq "authorized_keys is 600" 600 "$(stat -c %a ~/.ssh/authorized_keys)"
check_eq "authorized_keys has every key in ./keys" "$(cat "$REPO_DIR"/keys/* | wc -l)" "$(wc -l < ~/.ssh/authorized_keys)"
check "GitHub key generated" ssh-keygen -l -f ~/.ssh/id_ed25519.pub

# Simulate cloud-init's drop-in turning passwords back on: ours must still win.
echo "PasswordAuthentication yes" | sudo tee /etc/ssh/sshd_config.d/50-cloud-init.conf >/dev/null
sudo install -d /run/sshd
sshd_effective=$(sudo sshd -T 2>&1)
for kv in "permitrootlogin no" "passwordauthentication no" "kbdinteractiveauthentication no" "usepam yes"; do
  check "sshd: $kv" grep -qx "$kv" <<<"$sshd_effective"
done
sudo rm -f /etc/ssh/sshd_config.d/50-cloud-init.conf

# ---------------------------------------------------------------------------
section "Dotfiles"
check "dotfiles checked out" test -f ~/.bashrc -a -d ~/.git
check_eq "dotfiles remote switched to SSH" "$DOTFILES_REPO_SSH" "$(git -C ~ remote get-url origin)"
check_eq "dotfiles have no local changes" "" "$(git -C ~ status --porcelain --untracked-files=no)"

# ---------------------------------------------------------------------------
section "Ruby / Node"
export PATH="$HOME/.rbenv/bin:$HOME/.rbenv/shims:$PATH"
check_eq "ruby $RUBY_VERSION" "$RUBY_VERSION" "$(ruby -e 'print RUBY_VERSION')"
check "ruby has psych (libyaml)" ruby -ryaml -e 'YAML.load("a: 1")'
check "ruby has openssl" ruby -ropenssl -e 'OpenSSL::VERSION'
for g in $RUBY_GEMS; do check "gem $g" gem list -i "^$g\$"; done
check "jekyll runs" jekyll --version
check "node via nvm" bash -c 'source ~/.nvm/nvm.sh && node --version && npm --version'
check "login shell finds ruby and node" bash -lic 'command -v ruby && command -v node'

# ---------------------------------------------------------------------------
section "certbot"
check "certbot runs" certbot --version
check "renewal reloads nginx" sudo test -x /etc/letsencrypt/renewal-hooks/deploy/reload-nginx

# ---------------------------------------------------------------------------
section "nginx"
check "nginx -t" sudo nginx -t
for site in $(repo_sites); do
  check "site $site enabled" test -L "/etc/nginx/sites-enabled/$site"
done

# Content to serve.
for d in clifton.io dw mb media.clifton.io w126.net; do
  sudo mkdir -p "/srv/$d/.git"
  echo "hello from $d" | sudo tee "/srv/$d/index.html" >/dev/null
  echo "secret" | sudo tee "/srv/$d/.git/config" >/dev/null
done
echo "challenge-ok" | sudo install -D -m 644 /dev/stdin /var/www/letsencrypt/.well-known/acme-challenge/token123

if has_systemd; then sudo systemctl restart nginx; else sudo nginx -s stop 2>/dev/null; sleep 1; sudo nginx; fi
sleep 1

# req METHOD-less helper: prints "status location" for a URL, resolving the host to localhost.
req() { # url [extra curl args]
  local url=$1; shift
  local host port
  host=$(sed -E 's#^https?://([^/]+).*#\1#' <<<"$url")
  if [[ $url == https* ]]; then port=443; else port=80; fi
  curl -sk -o /dev/null -w '%{http_code} %{redirect_url}' --resolve "$host:$port:127.0.0.1" "$@" "$url"
}
body() { local host; host=$(sed -E 's#^https?://([^/]+).*#\1#' <<<"$1"); curl -sk --resolve "$host:443:127.0.0.1" --resolve "$host:80:127.0.0.1" "$1"; }
headers() { local host; host=$(sed -E 's#^https?://([^/]+).*#\1#' <<<"$1"); curl -skI --resolve "$host:443:127.0.0.1" "$1"; }

check_eq "http redirects to https"          "301 https://clifton.io/a?b=1"   "$(req 'http://clifton.io/a?b=1')"
check_eq "http redirect (other site)"       "301 https://mb.clifton.io/"     "$(req http://mb.clifton.io/)"
check_eq "ACME challenge served over http"  "challenge-ok"                   "$(body http://dw.clifton.io/.well-known/acme-challenge/token123)"
check_eq "clifton.io serves content"        "hello from clifton.io"          "$(body https://clifton.io/)"
check_eq "dw.clifton.io serves content"     "hello from dw"                  "$(body https://dw.clifton.io/)"
check_eq "mb.clifton.io serves content"     "hello from mb"                  "$(body https://mb.clifton.io/)"
check_eq "media.clifton.io serves content"  "hello from media.clifton.io"    "$(body https://media.clifton.io/)"
check_eq "w126.net serves content (http)"   "hello from w126.net"            "$(body http://w126.net/)"
check_eq "www redirects to apex"            "301 https://clifton.io/x"       "$(req https://www.clifton.io/x)"
check_eq "clifton.dev redirects"            "301 https://clifton.io/"        "$(req https://clifton.dev/anything)"
check_eq "clifton.es redirects"             "301 https://clifton.io/"        "$(req https://clifton.es/)"
check_eq "clifton.me old post redirect"     "301 https://clifton.io/travel/2010/10/23/honeymoon-trip.html" "$(req https://clifton.me/honeymoon-trip/)"
check_eq "clifton.me catch-all redirect"    "301 https://clifton.io/"        "$(req https://clifton.me/nope)"
check_eq "dotfiles not served"              "404 "                           "$(req https://clifton.io/.git/config)"
check_eq "missing page is 404"              "404 "                           "$(req https://clifton.io/missing.html)"

hdrs=$(headers https://clifton.io/)
check "HSTS header" grep -qi '^strict-transport-security: max-age=63072000' <<<"$hdrs"
check "nginx version hidden" grep -qix 'server: nginx\s*' <<<"$hdrs"
check "HTTP/2 offered" grep -q '^HTTP/2 200' <<<"$hdrs"

check "TLS 1.3 accepted" curl -sk -o /dev/null --tlsv1.3 --resolve clifton.io:443:127.0.0.1 https://clifton.io/
check "TLS 1.1 rejected" bash -c '! curl -sk -o /dev/null --tlsv1.1 --tls-max 1.1 --resolve clifton.io:443:127.0.0.1 https://clifton.io/'
check "unknown host: TLS handshake rejected" bash -c '! curl -sk -o /dev/null --resolve unknown.example:443:127.0.0.1 https://unknown.example/'
check "presents the right cert per site" bash -c \
  'echo | openssl s_client -connect 127.0.0.1:443 -servername mb.clifton.io 2>/dev/null | grep -q "subject=CN *= *mb.clifton.io"'

# ---------------------------------------------------------------------------
echo
if (( failures )); then printf '\033[31m%d check(s) failed\033[0m\n' "$failures"; exit 1; fi
printf '\033[32mAll checks passed\033[0m\n'
