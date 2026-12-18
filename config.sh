# Settings used by the install scripts. Any of these can be overridden from the
# environment, e.g.  RUBY_VERSION=4.0.9 ./install.sh

# Let's Encrypt account email (expiry notices, account recovery).
: "${CERTBOT_EMAIL:=brian@clifton.me}"

# Ruby (built with rbenv + ruby-build). See `rbenv install -l` for options.
: "${RUBY_VERSION:=3.4.9}"
: "${RUBY_GEMS:=bundler jekyll}"

# Node.js via nvm. NODE_VERSION accepts anything `nvm install` does (lts/*, 24, node, ...).
: "${NVM_VERSION:=v0.42.0}"
: "${NODE_VERSION:=lts/*}"

# Dotfiles checked out into $HOME.
: "${DOTFILES_REPO:=https://github.com/bsclifton/dotfiles.git}"
: "${DOTFILES_REPO_SSH:=git@github.com:bsclifton/dotfiles.git}"
: "${DOTFILES_BRANCH:=master}"

# Set to 1 to install everything but skip requesting certificates (e.g. DNS
# doesn't point at this droplet yet). Re-run ./scripts/install_certbot.sh later.
: "${SKIP_CERTS:=0}"

# Set to 1 to request certificates from Let's Encrypt's staging environment.
: "${CERTBOT_STAGING:=0}"
