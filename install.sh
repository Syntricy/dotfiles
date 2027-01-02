#!/usr/bin/env bash
#
# Bootstrap Syntricy's dotfiles on Arch Linux.
#
# Installs packages, sets up the shell (Oh My Zsh + Powerlevel10k), backs up
# existing configs, and symlinks this repository's dotfiles into $HOME.
#
# Usage: ./install.sh [options]
#
#   --wm sway|hyprland|both   Window manager setup to install (default: ask)
#   --sway / --hyprland       Shorthand for --wm sway / --wm hyprland
#   --configs-only   Only back up and symlink configs (no packages/shell)
#   --no-packages    Skip package installation
#   --no-shell       Skip Oh My Zsh / Powerlevel10k / chsh setup
#   --yes, -y        Answer yes to all prompts (non-interactive)
#   -h, --help       Show this help

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$REPO_DIR/packages"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

INSTALL_PACKAGES=1
SETUP_SHELL=1
ASSUME_YES=0
AUR_HELPER=""
WM=""
SKIP_CONFIGS=()

if [[ -t 1 ]]; then
  BOLD=$'\e[1m'
  DIM=$'\e[2m'
  RED=$'\e[31m'
  GREEN=$'\e[32m'
  YELLOW=$'\e[33m'
  RESET=$'\e[0m'
else
  BOLD=""
  DIM=""
  RED=""
  GREEN=""
  YELLOW=""
  RESET=""
fi

info() { printf '%s==>%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s==>%s %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die() { printf '%sERROR:%s %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Bootstrap Syntricy's dotfiles on Arch Linux.

Installs packages, sets up the shell (Oh My Zsh + Powerlevel10k), backs up
existing configs, and symlinks this repository's dotfiles into $HOME.

Usage: ./install.sh [options]

  --wm sway|hyprland|both   Window manager setup to install (default: ask)
  --sway / --hyprland       Shorthand for --wm sway / --wm hyprland
  --configs-only   Only back up and symlink configs (no packages/shell)
  --no-packages    Skip package installation
  --no-shell       Skip Oh My Zsh / Powerlevel10k / chsh setup
  --yes, -y        Answer yes to all prompts (non-interactive; picks both)
  -h, --help       Show this help
EOF
}

confirm() {
  (( ASSUME_YES )) && return 0
  local reply
  read -r -p "$1 [y/N] " reply
  [[ "$reply" =~ ^[Yy]$ ]]
}

while (($#)); do
  case "$1" in
    --wm)
      [[ $# -ge 2 ]] || die "--wm needs a value: sway, hyprland or both"
      WM="$2"; shift ;;
    --wm=*)         WM="${1#*=}" ;;
    --sway)         WM="sway" ;;
    --hyprland)     WM="hyprland" ;;
    --configs-only) INSTALL_PACKAGES=0; SETUP_SHELL=0 ;;
    --no-packages)  INSTALL_PACKAGES=0 ;;
    --no-shell)     SETUP_SHELL=0 ;;
    --yes|-y)       ASSUME_YES=1 ;;
    -h|--help)      usage; exit 0 ;;
    *)              die "Unknown option: $1 (try --help)" ;;
  esac
  shift
done

choose_wm() {
  if [[ -z "$WM" ]]; then
    if (( ASSUME_YES )) || [[ ! -t 0 ]]; then
      WM="both"
    else
      while :; do
        printf '\nChoose the window manager setup to install:\n'
        printf '  1) Sway\n'
        printf '  2) Hyprland\n'
        printf '  3) Both\n'
        read -r -p 'Selection [1-3]: ' choice || choice=3
        case "$choice" in
          1|sway|Sway)         WM="sway"; break ;;
          2|hyprland|Hyprland) WM="hyprland"; break ;;
          3|both|Both)         WM="both"; break ;;
          *) warn "Please enter 1, 2 or 3." ;;
        esac
      done
    fi
  fi

  case "$WM" in
    sway|hyprland) ;;
    both) ;;
    *) die "Invalid WM '$WM' (use sway, hyprland or both)" ;;
  esac

  case "$WM" in
    sway)     SKIP_CONFIGS=(hypr) ;;
    hyprland) SKIP_CONFIGS=(sway) ;;
    both)     SKIP_CONFIGS=() ;;
  esac

  info "Window manager setup: $WM"
}

require_arch() {
  [[ $EUID -ne 0 ]] || die "Run as your normal user, not root (the script calls sudo when needed)."
  [[ -d "$REPO_DIR/.config" && -f "$REPO_DIR/.zshrc" ]] \
    || die "Run this script from the dotfiles repository root."
  [[ -f /etc/os-release ]] || die "Cannot detect the distribution (/etc/os-release missing)."

  # shellcheck disable=SC1091
  . /etc/os-release
  if [[ "${ID:-}" != "arch" && "${ID_LIKE:-}" != *arch* ]]; then
    die "This installer targets Arch Linux (detected: ${PRETTY_NAME:-unknown})."
  fi
}

missing_pkgs() {
  local p
  for p in "$@"; do
    pacman -Q "$p" >/dev/null 2>&1 || printf '%s\n' "$p"
  done
}

install_pacman_list() {
  local label="$1"; shift
  local -a missing=()
  mapfile -t missing < <(missing_pkgs "$@")
  if ((${#missing[@]})); then
    info "Installing ${#missing[@]} missing $label package(s): ${missing[*]}"
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  else
    info "All $label packages are already installed."
  fi
}

ensure_base() {
  install_pacman_list "base" base-devel git curl
}

find_aur_helper() {
  if command -v yay >/dev/null 2>&1; then
    AUR_HELPER="yay"
  elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER="paru"
  fi
}

ensure_aur_helper() {
  find_aur_helper
  if [[ -n "$AUR_HELPER" ]]; then
    info "Using AUR helper: $AUR_HELPER"
    return
  fi

  info "No AUR helper found; building yay from the AUR..."
  local tmp
  tmp="$(mktemp -d)"
  git clone --depth=1 https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si --noconfirm)
  rm -rf "$tmp"
  AUR_HELPER="yay"
}

read_pkg_list() {
  local file="$1"
  [[ -f "$file" ]] || die "Missing package list: $file"
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$file" | grep -v '^$'
}

install_packages() {
  local -a pkgs=() missing=()

  mapfile -t pkgs < <(read_pkg_list "$PACKAGE_DIR/arch.txt")
  case "$WM" in
    sway)
      mapfile -t -O "${#pkgs[@]}" pkgs < <(read_pkg_list "$PACKAGE_DIR/sway.txt") ;;
    hyprland)
      mapfile -t -O "${#pkgs[@]}" pkgs < <(read_pkg_list "$PACKAGE_DIR/hyprland.txt") ;;
    both)
      mapfile -t -O "${#pkgs[@]}" pkgs < <(read_pkg_list "$PACKAGE_DIR/sway.txt")
      mapfile -t -O "${#pkgs[@]}" pkgs < <(read_pkg_list "$PACKAGE_DIR/hyprland.txt") ;;
  esac
  if ((${#pkgs[@]})); then
    install_pacman_list "official repository" "${pkgs[@]}"
  fi

  if [[ -f "$PACKAGE_DIR/aur.txt" ]]; then
    mapfile -t pkgs < <(read_pkg_list "$PACKAGE_DIR/aur.txt")
    if ((${#pkgs[@]})); then
      mapfile -t missing < <(missing_pkgs "${pkgs[@]}")
      if ((${#missing[@]})); then
        ensure_aur_helper
        info "Installing ${#missing[@]} missing AUR package(s) with $AUR_HELPER: ${missing[*]}"
        "$AUR_HELPER" -S --needed --noconfirm "${missing[@]}"
      else
        info "All AUR packages are already installed."
      fi
    fi
  fi
}

setup_shell() {
  local tmp omz_dir p10k_dir zsh_bin

  omz_dir="$HOME/.oh-my-zsh"
  p10k_dir="$omz_dir/custom/themes/powerlevel10k"

  if [[ ! -d "$omz_dir" ]]; then
    info "Installing Oh My Zsh..."
    tmp="$(mktemp -d)"
    curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$tmp/omz.sh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh "$tmp/omz.sh" --unattended --keep-zshrc
    rm -rf "$tmp"
  else
    info "Oh My Zsh already installed; skipping."
  fi

  if [[ ! -d "$p10k_dir" ]]; then
    info "Installing Powerlevel10k theme..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
  else
    info "Powerlevel10k already installed; skipping."
  fi

  zsh_bin="$(command -v zsh || true)"
  if [[ -n "$zsh_bin" && "${SHELL:-}" != *zsh ]]; then
    info "Setting zsh as the default shell..."
    if ! sudo chsh -s "$zsh_bin" "$USER"; then
      warn "Could not change the shell automatically. Run: chsh -s $zsh_bin"
    fi
  fi
}

link_configs() {
  local src name dest backed_up=0

  mkdir -p "$HOME/.config"

  for src in "$REPO_DIR"/.config/*; do
    [[ -e "$src" ]] || continue
    name="$(basename "$src")"

    if [[ " ${SKIP_CONFIGS[*]} " == *" $name "* ]]; then
      info "Skipping ~/.config/$name (not selected)"
      continue
    fi

    dest="$HOME/.config/$name"

    if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
      info "Already linked: ~/.config/$name"
      continue
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
      mkdir -p "$BACKUP_DIR/.config"
      info "Backing up ~/.config/$name"
      mv "$dest" "$BACKUP_DIR/.config/"
      backed_up=1
    fi

    ln -sfn "$src" "$dest"
    info "Linked ~/.config/$name"
  done

  for name in .zshrc .zprofile .p10k.zsh; do
    src="$REPO_DIR/$name"
    [[ -e "$src" ]] || continue
    dest="$HOME/$name"

    if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
      info "Already linked: ~/$name"
      continue
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
      mkdir -p "$BACKUP_DIR"
      info "Backing up ~/$name"
      mv "$dest" "$BACKUP_DIR/"
      backed_up=1
    fi

    ln -sfn "$src" "$dest"
    info "Linked ~/$name"
  done

  if ((backed_up)); then
    warn "Existing files were backed up to: $BACKUP_DIR"
  fi
}

main() {
  require_arch
  choose_wm

  info "Repository: $REPO_DIR"

  if ((INSTALL_PACKAGES)); then
    sudo -v || die "sudo authentication failed."
    ensure_base
    install_packages
  else
    info "Skipping package installation."
  fi

  if ((SETUP_SHELL)); then
    setup_shell
  else
    info "Skipping shell setup."
  fi

  link_configs

  printf '\n'
  info "Done!"
  cat <<EOF

Next steps:
  * Log out and back in (or reboot) so the shell and session pick up changes.
  * Start your selected session (${WM}) from a display manager, or manually:
EOF

  case "$WM" in
    sway)
      echo "      uwsm start sway.desktop" ;;
    hyprland)
      echo "      uwsm start hyprland.desktop" ;;
    both)
      echo "      uwsm start sway.desktop"
      echo "      uwsm start hyprland.desktop" ;;
  esac

  cat <<EOF
  * Machine-specific settings may need editing:
      ~/.config/hypr/monitors.lua       (monitor names/positions)
      ~/.config/waybar/config           (network interface names)
  * GPU drivers, a display manager, and the Skyrim cursor theme are not
    handled by this script.

EOF
}

main "$@"
