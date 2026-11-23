#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$HOME/dotfiles"
GITCONFIG_SRC="$DOTFILES_DIR/.gitconfig"
DOTFILES_REMOTE="git@github.com:auralisx/dotfiles.git"

# 1. Link gitconfig from dotfiles
# Manual: ln -sfn ~/dotfiles/.gitconfig ~/.gitconfig
echo "==> 1. Linking gitconfig"
ln -sfn "$GITCONFIG_SRC" "$HOME/.gitconfig"

# 2. Log in to GitHub with gh
# Manual: gh auth login -h github.com -p ssh -s admin:ssh_signing_key
echo "==> 2. Logging in to GitHub"
if gh auth status -h github.com >/dev/null 2>&1; then
  echo "    Already logged in"
else
  gh auth login -h github.com -p ssh -s admin:ssh_signing_key
fi

# 3. Make sure gh uses SSH for git operations
# Manual: gh config get git_protocol -h github.com
#         gh config set git_protocol ssh -h github.com
echo "==> 3. Setting git protocol to SSH"
if [[ "$(gh config get git_protocol -h github.com)" == "https" ]]; then
  gh config set git_protocol ssh -h github.com
fi

# 4. Switch the dotfiles remote from https to SSH
# Manual: cd ~/dotfiles && git remote set-url origin git@github.com:auralisx/dotfiles.git
echo "==> 4. Switching dotfiles remote to SSH"
git -C "$DOTFILES_DIR" remote set-url origin "$DOTFILES_REMOTE"
git -C "$DOTFILES_DIR" remote -v

# 5. Add the same SSH key to GitHub as a signing key
# Manual: gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title "Signing Key"
echo "==> 5. Adding signing key"
if gh ssh-key list | grep -q "signing"; then
  echo "    Signing key already on GitHub"
else
  gh ssh-key add "$HOME/.ssh/id_ed25519.pub" --type signing --title "Signing Key"
fi

# 6. Trust GitHub's host key (first connection prompt)
# Manual: ssh -T git@github.com
echo "==> 6. Testing SSH connection"
ssh -T git@github.com || true # exits 1 even on success, so ignore the code

echo "Done."
