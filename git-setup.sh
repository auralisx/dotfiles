#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_REMOTE="git@github.com:auralisx/dotfiles.git"
SIGNING_KEY="$HOME/.ssh/id_ed25519.pub"

# 1. Log in to GitHub with gh (also detects or creates an SSH auth key)
echo "==> 1. Logging in to GitHub"
if gh auth status -h github.com >/dev/null 2>&1; then
  echo "    Already logged in"
else
  gh auth login -h github.com -p ssh -s admin:ssh_signing_key
fi

# 2. Make sure gh uses SSH for git operations
echo "==> 2. Setting git protocol to SSH"
if [[ "$(gh config get git_protocol -h github.com)" == "https" ]]; then
  gh config set git_protocol ssh -h github.com
fi

# 3. Switch the dotfiles remote from https to SSH
echo "==> 3. Switching dotfiles remote to SSH"
git -C "$DOTFILES_DIR" remote set-url origin "$DOTFILES_REMOTE"
git -C "$DOTFILES_DIR" remote -v

# 4. Add the same SSH key to GitHub as a signing key
# (gh auth login only uploads it as an authentication key)
echo "==> 4. Adding signing key"
if [[ ! -f "$SIGNING_KEY" ]]; then
  echo "    Missing $SIGNING_KEY — generate one first with: ssh-keygen -t ed25519" >&2
  exit 1
fi

# Look for this machine's key, not just any signing key on the account
key="$(awk '{print $2}' "$SIGNING_KEY")"
keys="$(gh ssh-key list)"
if grep -F "$key" <<<"$keys" | grep -q "signing$"; then
  echo "    Signing key already on GitHub"
else
  gh ssh-key add "$SIGNING_KEY" --type signing --title "Signing Key ($(uname -n))"
fi

# 5. Trust GitHub's host key (first connection prompt)
# GitHub exits 1 on a successful login; anything else is a real failure
echo "==> 5. Testing SSH connection"
status=0
ssh -T git@github.com || status=$?
if [[ "$status" -ne 1 ]]; then
  echo "    SSH connection to GitHub failed" >&2
  exit 1
fi

echo "Done."
