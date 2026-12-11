#!/usr/bin/env bash
#
# Ubuntu setup: installs apt/snap packages and apps, shell tooling and links
# the dotfiles from this repo into $HOME.
#
# Usage:  ./ubuntu/setup.sh        (run as your user, not with sudo)
#
# Safe to re-run: already-installed things are skipped, and any existing
# dotfile that would be replaced is backed up to ~/.dotfiles-backup/<date>/.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
KEYRINGS=/etc/apt/keyrings
ARCH="$(dpkg --print-architecture)"
CODENAME="$(. /etc/os-release && echo "$VERSION_CODENAME")"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  ! %s\033[0m\n' "$*"; }

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this script as your normal user (it calls sudo when needed)." >&2
  exit 1
fi

# Add an apt repository with its signing key (idempotent).
#   add_repo <name> <key-url> <repo line without [signed-by]>
add_repo() {
  local name="$1" key_url="$2" line="$3"
  local key="$KEYRINGS/$name.gpg" list="/etc/apt/sources.list.d/$name.list"
  [ -f "$list" ] && return
  local tmp; tmp="$(mktemp)"
  curl -fsSL "$key_url" -o "$tmp"
  if grep -q -- '-----BEGIN PGP' "$tmp"; then
    sudo gpg --dearmor --yes -o "$key" "$tmp"
  else
    sudo install -m 644 "$tmp" "$key"
  fi
  rm -f "$tmp"
  sudo chmod 644 "$key"
  echo "deb [arch=$ARCH signed-by=$key] $line" | sudo tee "$list" >/dev/null
}

# --------------------------------------------------------------------------
# Base packages
# --------------------------------------------------------------------------
info "Updating system"
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get install -y ca-certificates curl wget gnupg apt-transport-https unzip
sudo install -d -m 0755 "$KEYRINGS"

# --------------------------------------------------------------------------
# Extra apt repositories
# --------------------------------------------------------------------------
info "Adding apt repositories"
add_repo github-cli https://cli.github.com/packages/githubcli-archive-keyring.gpg \
  "https://cli.github.com/packages stable main"
add_repo 1password https://downloads.1password.com/linux/keys/1password.asc \
  "https://downloads.1password.com/linux/debian/$ARCH stable main"
add_repo pgdg https://www.postgresql.org/media/keys/ACCC4CF8.asc \
  "https://apt.postgresql.org/pub/repos/apt $CODENAME-pgdg main"

# 1Password also needs its debsig policy for package verification
if [ ! -d /etc/debsig/policies/AC2D62742012EA22 ]; then
  sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22 /usr/share/debsig/keyrings/AC2D62742012EA22
  curl -fsSL https://downloads.1password.com/linux/debian/debsig/1password.pol |
    sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol >/dev/null
  curl -fsSL https://downloads.1password.com/linux/keys/1password.asc |
    sudo gpg --dearmor --yes -o /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg
fi

sudo apt-get update

# --------------------------------------------------------------------------
# apt packages
# --------------------------------------------------------------------------
APT_PACKAGES=(
  # shell / cli
  zsh git gh vim fzf parallel cmatrix neofetch
  # desktop
  terminator flameshot gnome-tweaks fonts-firacode
  # languages / build tools
  build-essential openjdk-17-jdk
  # databases
  postgresql-18 postgresql-18-postgis-3 postgresql-18-pgvector redis-server
  # apps
  1password
)

info "Installing apt packages"
for pkg in "${APT_PACKAGES[@]}"; do
  dpkg -s "$pkg" >/dev/null 2>&1 && continue
  sudo apt-get install -y "$pkg" || warn "could not install $pkg, skipping"
done

# --------------------------------------------------------------------------
# Chrome + VS Code (.deb packages; they add their own apt repo for updates)
# --------------------------------------------------------------------------
install_deb() {
  local pkg="$1" url="$2" tmp
  dpkg -s "$pkg" >/dev/null 2>&1 && return
  info "Installing $pkg"
  tmp="$(mktemp --suffix=.deb)"
  curl -fsSL "$url" -o "$tmp"
  sudo apt-get install -y "$tmp" || warn "could not install $pkg"
  rm -f "$tmp"
}
install_deb google-chrome-stable https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
install_deb code "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"

# --------------------------------------------------------------------------
# Snap apps
# --------------------------------------------------------------------------
SNAPS=(spotify slack discord bruno dbeaver-ce)
SNAPS_CLASSIC=(aws-cli)

if command -v snap >/dev/null 2>&1; then
  info "Installing snaps"
  for s in "${SNAPS[@]}"; do
    snap list "$s" >/dev/null 2>&1 || sudo snap install "$s" || warn "could not install $s"
  done
  for s in "${SNAPS_CLASSIC[@]}"; do
    snap list "$s" >/dev/null 2>&1 || sudo snap install "$s" --classic || warn "could not install $s"
  done
else
  warn "snap not available, skipping: ${SNAPS[*]} ${SNAPS_CLASSIC[*]}"
fi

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
echo "  - see ubuntu/README.md for the GNOME theme and manual installs"
