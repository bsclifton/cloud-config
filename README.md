## cloud-config

Build configuration used for my Digital Ocean Droplet.

This server hosts a few of my websites:
- [clifton.io](https://github.com/bsclifton/clifton.io)
- [mb.clifton.io](https://github.com/bsclifton/mb.clifton.io)
- dw.clifton.io, media.clifton.io, w126.net
- clifton.me, clifton.dev, clifton.es (redirects to clifton.io)

Configuration is installed on top of [Ubuntu 24.04 LTS](https://releases.ubuntu.com/noble/) (Noble Numbat).

This repo does not cover mail setup. For that, you [can follow this article](https://www.digitalocean.com/community/tutorials/how-to-install-and-configure-postfix-as-a-send-only-smtp-server-on-ubuntu-16-04).

### Installing

1. Create a new droplet on Digital Ocean. Choose the `Ubuntu 24.04 (LTS) x64` image.
2. Point DNS for the domains at the new droplet (needed for Let's Encrypt; see [Certificates](#certificates)).
3. SSH to the host (`ssh root@ip-address-here`).
4. [Create a new user with sudo access](https://www.digitalocean.com/community/tutorials/how-to-create-a-sudo-user-on-ubuntu-quickstart) and switch to this new user.
```
adduser --gecos GECOS brian
# prompted for password
usermod -aG sudo brian
su - brian
```
5. Run the following commands (as that user, not root):
```sh
sudo apt update && sudo apt install -y git
git clone https://github.com/bsclifton/cloud-config.git
cd cloud-config/ && ./install.sh
```

`install.sh` is safe to re-run; each step skips work that's already done. Steps can also be run on their own, e.g. `./scripts/install_certbot.sh`.

After the install, the script will print an SSH key to stdout (add this public key to your GitHub profile). Log out and back in to pick up rbenv/nvm in your shell.

Versions and other settings (Ruby version, gems, Node version, Let's Encrypt email) are in [`config.sh`](config.sh), and can be overridden with environment variables.

### About this configuration

| Script | What it does |
| --- | --- |
| `install_base.sh` | apt upgrade; installs nginx, ufw, unattended-upgrades, vim, and Ruby build dependencies; makes full vim the editor everywhere; removes nano |
| `install_ssh.sh` | generates `~/.ssh/id_ed25519` for GitHub; installs every key in `./keys` as `authorized_keys`; disables root login and password login |
| `install_dotfiles.sh` | checks out [my personal dotfiles](https://github.com/bsclifton/dotfiles/) into the home directory |
| `install_ruby.sh` | Ruby via [rbenv](https://github.com/rbenv/rbenv) + ruby-build, plus bundler and jekyll |
| `install_nodejs.sh` | [nvm](https://github.com/nvm-sh/nvm) and the current Node.js LTS |
| `install_nginx.sh` | nginx config (see below) |
| `install_certbot.sh` | certbot and a certificate for each site (see below) |
| `install_firewall.sh` | ufw: allow only SSH, HTTP and HTTPS |

SSH hardening is a drop-in file, [`etc/ssh/sshd_config.d/00-hardening.conf`](etc/ssh/sshd_config.d/00-hardening.conf), rather than edits to `sshd_config`. To get SSH access, put your public key under `./keys`.

#### nginx

- Each site is one file in [`etc/nginx/sites-available/`](etc/nginx/sites-available/), containing only its HTTPS server(s).
- [`sites-available/default`](etc/nginx/sites-available/default) redirects all HTTP to HTTPS, answers Let's Encrypt challenges, and rejects TLS for unknown hostnames.
- TLS settings are shared in [`snippets/tls.conf`](etc/nginx/snippets/tls.conf): Mozilla's intermediate profile (TLS 1.2/1.3), HSTS, HTTP/2.
- Site content goes in `/srv/<site>/` (not managed by this repo).
- Check the result with [Qualys SSL Labs](https://www.ssllabs.com/ssltest/analyze.html?d=clifton.io).

To add a site: create `etc/nginx/sites-available/<name>` (copy an existing one), then run `./scripts/install_nginx.sh && ./scripts/install_certbot.sh`.

#### Certificates

Certificates come from Let's Encrypt via certbot, using the webroot method, so nginx keeps running during issuance and renewal.

- The certificate name and domains for each site are read from its nginx file: the `/etc/letsencrypt/live/<name>/` path and its `server_name`s.
- A site is only enabled once its certificate exists. nginx can always start, even on a fresh machine with no certificates.
- If DNS isn't pointing at the droplet yet, that domain is skipped and the other sites carry on. Fix DNS, then re-run `./scripts/install_certbot.sh`. `SKIP_CERTS=1 ./install.sh` skips certificates entirely.
- Renewal is automatic (`certbot.timer`), and nginx is reloaded after each renewal. To test: `sudo certbot renew --dry-run`.
- To list certificates: `sudo certbot certificates`.

### Testing

`./test/run.sh` runs `install.sh` in a fresh Ubuntu 24.04 container (needs docker or podman), then checks the result. It covers nginx responses (redirects, TLS versions, HSTS, per-site certificates), the effective sshd settings, Ruby, Node, dotfiles and certbot. Certificates are replaced by self-signed stand-ins, since the container isn't reachable from Let's Encrypt.

The same test, plus [shellcheck](https://www.shellcheck.net/), runs in GitHub Actions on every push and weekly (`.github/workflows/test.yml`).

### Staying up to date

Security updates are installed automatically every day by `unattended-upgrades`.

There are also two scripts which can be run:
- `~/cloud-config/scripts/maintenance.sh`: this script will run `apt update` and `apt upgrade`, and say if a reboot is needed. This should be run regularly.
- `~/cloud-config/scripts/upgrade.sh`: this script will run `apt dist-upgrade`. This should only be run manually.
