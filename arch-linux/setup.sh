#!/usr/bin/env bash
#
# Arch Linux setup: installs pacman/AUR packages and apps, shell tooling and
# links the dotfiles from this repo into $HOME.
#
# Usage:  ./arch-linux/setup.sh    (run as your user, not with sudo)
#
# Safe to re-run: already-installed things are skipped, and any existing
# dotfile that would be replaced is backed up to ~/.dotfiles-backup/<date>/.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  ! %s\033[0m\n' "$*"; }

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this script as your normal user (it calls sudo when needed; makepkg refuses root)." >&2
  exit 1
fi

# --------------------------------------------------------------------------
# System update + yay (AUR helper)
# --------------------------------------------------------------------------
info "Updating system"
sudo pacman -Syu --needed --noconfirm git base-devel curl wget unzip

if ! command -v yay >/dev/null 2>&1; then
  info "Installing yay"
  tmp="$(mktemp -d)"
  git clone --depth=1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi

# --------------------------------------------------------------------------
# Packages (official repos + AUR, all through yay)
# --------------------------------------------------------------------------
PACKAGES=(
  # shell / cli
  zsh vim github-cli fzf parallel fastfetch cmatrix aws-cli-v2
  # desktop
  terminator flameshot ttf-fira-code gnome-browser-connector gnome-keyring libsecret seahorse
  # languages / build tools
  jdk17-openjdk gradle
  # databases
  postgresql postgis pgvector valkey
  # apps (official repos)
  discord dbeaver
  # apps (AUR)
  google-chrome visual-studio-code-bin 1password spotify slack-desktop bruno-bin
)

# The 1Password AUR package checks its signature against this key
gpg --list-keys 3FEF9748469ADBE15DA7CA80AC2D62742012EA22 >/dev/null 2>&1 ||
  curl -fsSL https://downloads.1password.com/linux/keys/1password.asc | gpg --import

info "Installing packages"
for pkg in "${PACKAGES[@]}"; do
  pacman -Qi "$pkg" >/dev/null 2>&1 && continue
  yay -S --needed --noconfirm "$pkg" || warn "could not install $pkg, skipping"
done

# --------------------------------------------------------------------------
# Oh My Zsh + spaceship + zsh-autosuggestions
# --------------------------------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

[ -d "$ZSH_CUSTOM/themes/spaceship-prompt" ] ||
  git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt.git "$ZSH_CUSTOM/themes/spaceship-prompt"
[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] ||
  git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"

if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  info "Setting zsh as the default shell"
  chsh -s "$(command -v zsh)"
fi

# --------------------------------------------------------------------------
# nvm + Node, yarn, bun, uv, Claude Code
# --------------------------------------------------------------------------
if [ ! -d "$HOME/.nvm" ]; then
  info "Installing nvm"
  PROFILE=/dev/null bash -c "$(curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh)"
fi
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh"
info "Installing Node 24 with nvm"
nvm install 24
nvm alias default 24
corepack enable # provides yarn

if ! command -v bun >/dev/null 2>&1 && [ ! -x "$HOME/.bun/bin/bun" ]; then
  info "Installing bun"
  curl -fsSL https://bun.sh/install | bash
fi

if ! command -v uv >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/uv" ]; then
  info "Installing uv"
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi

if ! command -v claude >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/claude" ]; then
  info "Installing Claude Code CLI"
  curl -fsSL https://claude.ai/install.sh | bash
fi

# --------------------------------------------------------------------------
# PostgreSQL: initialise the data directory once
# --------------------------------------------------------------------------
if pacman -Qi postgresql >/dev/null 2>&1 && [ ! -f /var/lib/postgres/data/PG_VERSION ]; then
  info "Initialising PostgreSQL"
  sudo -u postgres initdb -D /var/lib/postgres/data
  echo "  start it with: sudo systemctl enable --now postgresql"
fi

# --------------------------------------------------------------------------
# Dotfiles
# --------------------------------------------------------------------------
link() {
  local src="$DOTFILES_DIR/$1" dest="$HOME/$1"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$1")"
    mv "$dest" "$BACKUP_DIR/$1"
    echo "  backed up ~/$1"
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "  linked ~/$1"
}

info "Linking dotfiles"
link .zshrc
link .gitconfig
link .config/git/ignore
link .config/terminator/config

if [ ! -f "$HOME/.zshrc.local" ]; then
  cat > "$HOME/.zshrc.local" <<'EOF'
# Private exports (tokens, API keys, ...). This file is NOT tracked in git.
# export NPM_TOKEN=...
EOF
  chmod 600 "$HOME/.zshrc.local"
  echo "  created ~/.zshrc.local (fill in your secrets)"
fi

info "Done! Log out and back in (for zsh), then:"
echo "  - fill in ~/.zshrc.local with your tokens"
echo "  - add your SSH keys to ~/.ssh and run 'gh auth login'"
echo "  - see arch-linux/README.md for the GNOME theme and manual steps"
