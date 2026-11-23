#!/usr/bin/env bash
# setup-git.sh: link gitconfig, log in with gh (SSH), switch dotfiles remote to SSH.
set -euo pipefail

DOTFILES_DIR="$HOME/dotfiles"
GITCONFIG_SRC="$DOTFILES_DIR/.gitconfig"   # adjust to where it lives in your repo
DOTFILES_REMOTE="git@github.com:auralisx/dotfiles.git"

echo "==> Linking gitconfig"
ln -sfn "$GITCONFIG_SRC" "$HOME/.gitconfig"

echo "==> Logging in to GitHub"
if gh auth status -h github.com >/dev/null 2>&1; then
    echo "    Already logged in"
else
    gh auth login -h github.com -p ssh
fi

echo "==> Setting git protocol to SSH"
if [[ "$(gh config get git_protocol -h github.com)" == "https" ]]; then
    gh config set git_protocol ssh -h github.com
fi

echo "==> Switching dotfiles remote to SSH"
git -C "$DOTFILES_DIR" remote set-url origin "$DOTFILES_REMOTE"
git -C "$DOTFILES_DIR" remote -v
