#!/bin/bash

set -euo pipefail

IFS=$'\n\t'

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_FILE="$DOTFILES_DIR/packages/packages.txt"

BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d%H%M%S)"

# ───────────────────────────────────────────────────────────
# Configuration
# ───────────────────────────────────────────────────────────

CONFIGS=(
  fish/config.fish
  ghostty
  git
  mise
  niri
  noctalia
  nvim
  nix
  zed
  yazi
  zellij
  swayimg
  lazygit
  systemd
  mimeapps.list
  code-flags.conf
  electron-flags.conf
)

HOME_FILES=(
  .bashrc
  .gitconfig
)

SYSTEM_SERVICES=(
  systemd-boot-update.service
  btrfs-scrub@-.timer
  systemd-resolved
  paccache.timer
  reflector.timer
  snapper-boot.timer
  snapper-cleanup.timer
  snapper-timeline.timer
  nix-daemon.service
)

USER_SERVICES=(
  oo7-daemon.service
)

info() {
  printf "\n==> %s\n" "$*"
}

warn() {
  printf "warning: %s\n" "$*" >&2
}

# ───────────────────────────────────────────────────────────
# Functions
# ───────────────────────────────────────────────────────────

setup_pacman() {
  info "Enabling VerbosePkgLists in pacman.conf..."
  sudo sed -i 's/^#VerbosePkgLists$/VerbosePkgLists/' /etc/pacman.conf
}

read_pkg_file() {
  local file="$1"
  sed -n 's/#.*//; s/^[[:space:]]*//; s/[[:space:]]*$//; /./p' "$file" | sort -u
}

install_packages() {
  info "Installing pacman packages..."
  if [[ ! -f "$PACKAGES_FILE" ]]; then
    warn "Package list not found: $PACKAGES_FILE"
    return 1
  fi

  local -a pkgs=()
  mapfile -t pkgs < <(read_pkg_file "$PACKAGES_FILE")
  sudo pacman -Syu --needed "${pkgs[@]}"
}

backup_and_link() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  # Already linked to the exact source — nothing to do.
  if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
    return 0
  fi

  if [[ -e "$dst" || -L "$dst" ]]; then
    local rel="${dst#"$HOME"/}"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$dst" "$BACKUP_DIR/$rel"
  fi

  ln -sfn "$src" "$dst"
}

setup_dotfiles() {
  info "Linking dotfiles..."

  for item in "${CONFIGS[@]}"; do
    backup_and_link \
      "$DOTFILES_DIR/.config/$item" \
      "$HOME/.config/$item"
  done

  for item in "${HOME_FILES[@]}"; do
    backup_and_link \
      "$DOTFILES_DIR/$item" \
      "$HOME/$item"
  done
}

enable_services() {
  info "Enabling services..."

  for svc in "${SYSTEM_SERVICES[@]}"; do
    sudo systemctl enable --now "$svc" || warn "Could not enable $svc"
  done

  for svc in "${USER_SERVICES[@]}"; do
    systemctl --user enable --now "$svc" 2>/dev/null ||
      systemctl --user enable "$svc" ||
      warn "Could not enable user service $svc"
  done
}

setup_oo7_pam() {
  [[ -f /usr/lib/security/pam_oo7.so ]] || return 0
  info "Configuring pam_oo7 for TTY login..."

  if ! grep -q "pam_oo7.so" /etc/pam.d/login; then
    sudo cp /etc/pam.d/login /etc/pam.d/login.bak
    sudo sed -i \
      -e '/^auth.*include.*system-local-login/a auth       optional     pam_oo7.so' \
      -e '/^session.*include.*system-local-login/a session    optional     pam_oo7.so auto_start' \
      /etc/pam.d/login
  fi

  if ! grep -q "pam_oo7.so" /etc/pam.d/passwd; then
    sudo cp /etc/pam.d/passwd /etc/pam.d/passwd.bak
    echo "password   optional     pam_oo7.so" | sudo tee -a /etc/pam.d/passwd >/dev/null
  fi
}

# Snapper config for root. If /.snapshots is already a mounted subvolume
# (e.g. @snapshots from fstab), swap it for snapper's own before creating
# the config, then remount it. Everything after the config is created runs
# every time, so re-running repairs an interrupted setup.
setup_snapper() {
  [[ "$(findmnt -no FSTYPE /)" == "btrfs" ]] || return 0

  info "Configuring snapper..."

  if ! sudo snapper list-configs 2>/dev/null | grep -qw root; then
    if findmnt -n /.snapshots >/dev/null; then
      sudo umount /.snapshots
      sudo rmdir /.snapshots
      sudo snapper -c root create-config /
      sudo btrfs subvolume delete /.snapshots
    else
      sudo snapper -c root create-config /
    fi
  fi

  sudo mkdir -p /.snapshots
  sudo mount -a
  sudo chmod 750 /.snapshots

  sudo snapper -c root set-config \
    TIMELINE_LIMIT_HOURLY=5 \
    TIMELINE_LIMIT_DAILY=7 \
    TIMELINE_LIMIT_WEEKLY=0 \
    TIMELINE_LIMIT_MONTHLY=0 \
    TIMELINE_LIMIT_YEARLY=0
}

# 4G swapfile, only if there is a separate btrfs subvolume mounted at /swap
# and no other swap (such as zram from archinstall) is active.
setup_swap() {
  [[ "$(findmnt -no FSTYPE /swap)" == "btrfs" ]] || return 0
  [[ -z "$(swapon --show --noheadings)" ]] || return 0

  info "Setting up swapfile..."
  if [[ ! -f /swap/swapfile ]]; then
    sudo btrfs filesystem mkswapfile --size 4g /swap/swapfile
  fi
  if ! grep -q "^/swap/swapfile" /etc/fstab; then
    echo "/swap/swapfile none swap defaults 0 0" | sudo tee -a /etc/fstab >/dev/null
  fi
  sudo swapon /swap/swapfile
}

# Keep bluetooth off at boot; turn it on when needed
setup_bluetooth() {
  [[ -f /etc/bluetooth/main.conf ]] || return 0
  info "Disabling bluetooth at boot..."
  sudo sed -i 's/^#\?AutoEnable=.*/AutoEnable=false/' /etc/bluetooth/main.conf
}

setup_rootless_podman() {
  if ! grep -q "^${USER}:" /etc/subuid || ! grep -q "^${USER}:" /etc/subgid; then
    info "Configuring rootless podman subuids/subgids..."
    sudo usermod --add-subuids 100000-165535 --add-subgids 100000-165535 "$USER"
    podman system migrate
  fi
}

install_rust_tools() {
  info "Configuring Rust toolchain and LSP tools..."

  if ! rustup show active-toolchain >/dev/null 2>&1; then
    rustup default stable
  fi

  rustup component add rust-analyzer

  if ! command -v phpantom_lsp >/dev/null 2>&1 && [[ ! -x "$HOME/.cargo/bin/phpantom_lsp" ]]; then
    cargo binstall -y phpantom_lsp
  fi
}

# Global tools listed in .config/mise/config.toml
install_mise_tools() {
  info "Installing mise tools..."
  mise -C "$HOME" install
}

# ───────────────────────────────────────────────────────────
# Run
# ───────────────────────────────────────────────────────────

case "${1:-}" in
  "")
    setup_pacman
    install_packages
    setup_dotfiles
    enable_services
    setup_oo7_pam
    setup_snapper
    setup_swap
    setup_bluetooth
    setup_rootless_podman
    install_rust_tools
    install_mise_tools
    info "Setup complete."
    ;;
  --link)
    setup_dotfiles
    info "Linking complete."
    ;;
  -h | --help)
    echo "Usage: $0 [--link]"
    exit 0
    ;;
  *)
    echo "Unknown option: $1" >&2
    echo "Usage: $0 [--link]" >&2
    exit 1
    ;;
esac
