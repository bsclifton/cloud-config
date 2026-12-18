#!/bin/bash
# Ruby via rbenv + ruby-build. https://github.com/rbenv/rbenv
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# Clone, or update an existing checkout (needed to see new Ruby versions).
clone_or_update() {
  if [[ -d "$2/.git" ]]; then git -C "$2" pull -q --ff-only; else git clone -q "$1" "$2"; fi
}
clone_or_update https://github.com/rbenv/rbenv.git ~/.rbenv
clone_or_update https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build

# This script runs non-interactively, so ~/.bashrc (which sets up rbenv for
# login shells) doesn't apply here. Put rbenv on PATH directly.
export PATH="$HOME/.rbenv/bin:$HOME/.rbenv/shims:$PATH"

# --skip-existing makes re-runs fast.
RUBY_CONFIGURE_OPTS=--disable-install-doc rbenv install --skip-existing "$RUBY_VERSION"
rbenv global "$RUBY_VERSION"

# shellcheck disable=SC2086 # RUBY_GEMS is a space-separated list
gem install --no-document $RUBY_GEMS
rbenv rehash
ruby --version
