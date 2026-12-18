#!/bin/bash
# Check out my dotfiles into $HOME (overwrites .bashrc, .profile, etc.).
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

install -d -m 700 ~/.ssh
if ! ssh-keygen -F github.com >/dev/null 2>&1; then
  ssh-keyscan -t ed25519,rsa,ecdsa github.com >> ~/.ssh/known_hosts 2>/dev/null
fi

cd ~
if [[ ! -d .git ]]; then
  git init -q -b "$DOTFILES_BRANCH"
fi

# Pull over HTTPS (the GitHub SSH key isn't registered yet), then switch the
# remote to SSH for future pushes.
git remote remove origin 2>/dev/null || true
git remote add origin "$DOTFILES_REPO"
git fetch -q origin "$DOTFILES_BRANCH"
git checkout -q -f -B "$DOTFILES_BRANCH" "origin/$DOTFILES_BRANCH"
git branch -q --set-upstream-to="origin/$DOTFILES_BRANCH"
git remote set-url origin "$DOTFILES_REPO_SSH"
