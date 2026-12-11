#!/usr/bin/env bash
#
# macOS setup: installs Homebrew packages/apps, shell tooling and links the
# dotfiles from this repo into $HOME.
#
# Usage:  ./mac/setup.sh
#
# Safe to re-run: already-installed things are skipped, and any existing
# dotfile that would be replaced is backed up to ~/.dotfiles-backup/<date>/.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

# --------------------------------------------------------------------------
# Xcode Command Line Tools
# --------------------------------------------------------------------------
if ! xcode-select -p >/dev/null 2>&1; then
  info "Installing Xcode Command Line Tools (finish the dialog, then re-run this script)"
  xcode-select --install
  exit 0
fi

# --------------------------------------------------------------------------
# Homebrew
# --------------------------------------------------------------------------
if ! command -v brew >/dev/null 2>&1; then
  info "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

info "Updating Homebrew"
brew update

FORMULAE=(
  # shell / cli
  git
  gh
  vim
  fzf
  parallel
  neofetch
  cmatrix
  spaceship
  zsh-autosuggestions
  awscli
  # languages / build tools
  node
  yarn
  openjdk@17
  gradle
  # databases
  postgresql@18
  postgis
  pgvector
  redis@6.2
)

CASKS=(
  # dev
  iterm2
  visual-studio-code
  dbeaver-community
  bruno
  zulu@8
  android-commandlinetools
  android-platform-tools
  # apps
  1password
  google-chrome
  claude
  chatgpt
  figma
  slack
  discord
  whatsapp
  spotify
  logi-options+
)

info "Installing formulae"
for f in "${FORMULAE[@]}"; do
  brew list --formula "$f" >/dev/null 2>&1 || brew install "$f"
done

info "Installing apps (casks)"
for c in "${CASKS[@]}"; do
  # skip apps that were installed manually (outside Homebrew)
  brew list --cask "$c" >/dev/null 2>&1 || brew install --cask "$c" || echo "  ! could not install $c, skipping"
done

# --------------------------------------------------------------------------
# Oh My Zsh
# --------------------------------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh"
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# --------------------------------------------------------------------------
# nvm + Node LTS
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

# --------------------------------------------------------------------------
# bun, uv, Claude Code
# --------------------------------------------------------------------------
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

if [ ! -f "$HOME/.zshrc.local" ]; then
  cat > "$HOME/.zshrc.local" <<'EOF'
# Private exports (tokens, API keys, ...). This file is NOT tracked in git.
# export NPM_TOKEN=...
# export ATLASSIAN_USER_EMAIL=...
# export ATLASSIAN_API_TOKEN=...
EOF
  chmod 600 "$HOME/.zshrc.local"
  echo "  created ~/.zshrc.local (fill in your secrets)"
fi

# --------------------------------------------------------------------------
# iTerm2: load preferences from this repo
# --------------------------------------------------------------------------
info "Pointing iTerm2 at the repo's preferences"
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$DOTFILES_DIR/iterm2_profile"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true

info "Done! Open a new terminal, then:"
echo "  - fill in ~/.zshrc.local with your tokens"
echo "  - add your SSH keys to ~/.ssh and run 'gh auth login'"
echo "  - install the remaining apps listed in mac/README.md"
