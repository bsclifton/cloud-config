#!/bin/bash
# Node.js via nvm. https://github.com/nvm-sh/nvm
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

export NVM_DIR="$HOME/.nvm"
if [[ ! -s "$NVM_DIR/nvm.sh" ]]; then
  # PROFILE=/dev/null: the dotfiles' .bashrc already loads nvm, so don't let
  # the installer append to it (that would leave the dotfiles repo dirty).
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | PROFILE=/dev/null bash
fi

# nvm isn't compatible with `set -u`.
set +u
# shellcheck source=/dev/null
source "$NVM_DIR/nvm.sh"
nvm install "$NODE_VERSION"
nvm alias default "$NODE_VERSION"
node --version
