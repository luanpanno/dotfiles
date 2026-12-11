# Arch Linux setup

Script and app list to set up a new Arch Linux machine (GNOME desktop).

## Quick start

```bash
sudo pacman -S --needed git
git clone https://github.com/luanpanno/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
./arch-linux/setup.sh
```

Run it as your normal user; it asks for `sudo` when it needs it (`makepkg`
refuses to run as root).

`setup.sh` will:

1. Update the system and install [yay](https://github.com/Jguer/yay) (AUR helper)
2. Install the packages and apps listed below, from the official repos and the AUR
3. Install [Oh My Zsh](https://ohmyz.sh) with the [spaceship](https://spaceship-prompt.sh) prompt and [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), and make zsh the default shell
4. Install [nvm](https://github.com/nvm-sh/nvm) (+ Node 24 and yarn via corepack), [bun](https://bun.sh), [uv](https://docs.astral.sh/uv/) and [Claude Code](https://claude.com/claude-code)
5. Initialise the PostgreSQL data directory (first run only)
6. Symlink `.zshrc`, `.gitconfig`, `.config/git/ignore` and `.config/terminator/config` from this repo into `$HOME` (existing files are backed up to `~/.dotfiles-backup/<date>/`)
7. Create an empty `~/.zshrc.local` for secrets

It's safe to run more than once. A package that fails to install is reported
and skipped, so one broken package doesn't stop the rest.

### Secrets

No tokens or keys live in this repo. `.zshrc` sources `~/.zshrc.local` if it
exists, so put things like `NPM_TOKEN` there. SSH keys (`~/.ssh`) and `gh`
auth must be set up by hand.

### After the script

```bash
sudo systemctl enable --now postgresql
```

```bash
sudo systemctl enable --now valkey
```

## Apps

| App | What for | Download | Package |
| --- | --- | --- | --- |
| Terminator | Terminal | https://gnome-terminator.org | `terminator` |
| Visual Studio Code | Editor | https://code.visualstudio.com | `visual-studio-code-bin` (AUR) |
| Google Chrome | Browser | https://www.google.com/chrome | `google-chrome` (AUR) |
| 1Password | Password manager | https://1password.com/downloads/linux | `1password` (AUR) |
| DBeaver | Database client | https://dbeaver.io/download | `dbeaver` |
| Bruno | API client | https://www.usebruno.com/downloads | `bruno-bin` (AUR) |
| Slack | Chat | https://slack.com/downloads/linux | `slack-desktop` (AUR) |
| Discord | Chat | https://discord.com/download | `discord` |
| Spotify | Music | https://www.spotify.com/download/linux | `spotify` (AUR) |
| Flameshot | Screenshots | https://flameshot.org | `flameshot` |
| GNOME keyring + Seahorse | Secret storage | https://wiki.gnome.org/Projects/GnomeKeyring | `gnome-keyring`, `seahorse` |

Not available for Linux (use the web version): Claude
([claude.ai](https://claude.ai)), ChatGPT ([chatgpt.com](https://chatgpt.com)),
Figma ([figma.com](https://www.figma.com)).

## Command line tools

| Package | What for |
| --- | --- |
| [zsh](https://www.zsh.org), [vim](https://www.vim.org), [git](https://git-scm.com) | Shell, editor, version control |
| [github-cli](https://cli.github.com) | GitHub CLI |
| [fzf](https://github.com/junegunn/fzf), [parallel](https://www.gnu.org/software/parallel) | Fuzzy finder, parallel jobs |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch), [cmatrix](https://github.com/abishekvashok/cmatrix) | Fun stuff (fastfetch replaces neofetch, which left the Arch repos) |
| [aws-cli-v2](https://aws.amazon.com/cli) | AWS CLI |
| [jdk17-openjdk](https://openjdk.org), [gradle](https://gradle.org) | Java / Android builds |
| [postgresql](https://www.postgresql.org), [postgis](https://postgis.net), [pgvector](https://github.com/pgvector/pgvector) | Database |
| [valkey](https://valkey.io) | Redis-compatible cache (Arch's replacement for `redis`) |
| ttf-fira-code | Terminal font |
| [nvm](https://github.com/nvm-sh/nvm), Node 24, yarn | JavaScript (installed by script) |
| [bun](https://bun.sh), [uv](https://docs.astral.sh/uv/), [Claude Code](https://claude.com/claude-code) | Runtimes / tools (installed by script) |

## GNOME theme (manual)

- Gnome extension -> https://extensions.gnome.org/extension/19/user-themes/
- GTK theme -> https://www.opendesktop.org/p/1013698/
- Icons theme -> https://www.gnome-look.org/p/1296407/
