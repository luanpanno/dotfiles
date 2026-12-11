<div align="center">

# 🛠️ Dotfiles

**My personal dev environment: shell, git and terminal config, plus one-command setup scripts for macOS, Ubuntu and Arch Linux.**

[![macOS](https://img.shields.io/badge/macOS-000000?style=for-the-badge&logo=apple&logoColor=white)](mac/README.md)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](ubuntu/README.md)
[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)](arch-linux/README.md)

[![Lint](https://github.com/luanpanno/dotfiles/actions/workflows/lint.yml/badge.svg)](https://github.com/luanpanno/dotfiles/actions/workflows/lint.yml)
![Shell](https://img.shields.io/badge/shell-zsh-89e051?logo=gnu-bash&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

</div>

---

## ✨ Features

- **One script per OS**: installs apps, CLI tools, runtimes and links the dotfiles. Safe to re-run.
- **Zsh** with [Oh My Zsh](https://ohmyz.sh), the [Spaceship](https://spaceship-prompt.sh) prompt, [autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and automatic `nvm use` when a folder has an `.nvmrc`.
- **Git** config with short aliases and a global ignore file.
- **Terminal** profiles for [iTerm2](https://iterm2.com) (macOS) and [Terminator](https://gnome-terminator.org) (Linux) with the Fira Code font.
- **Node** via [nvm](https://github.com/nvm-sh/nvm), plus [bun](https://bun.sh), [uv](https://docs.astral.sh/uv/) and [Claude Code](https://claude.com/claude-code).
- **No secrets in git**: tokens live in an untracked `~/.zshrc.local`.
- **Backups**: any file the scripts replace is moved to `~/.dotfiles-backup/<date>/`.

## 🚀 Quick start

Clone the repo, then run the script for your OS:

```bash
git clone https://github.com/luanpanno/dotfiles.git ~/dev/dotfiles
```

```bash
cd ~/dev/dotfiles
```

| OS | Command | Details |
| --- | --- | --- |
| macOS | `./mac/setup.sh` | [mac/README.md](mac/README.md) |
| Ubuntu | `./ubuntu/setup.sh` | [ubuntu/README.md](ubuntu/README.md) |
| Arch Linux | `./arch-linux/setup.sh` | [arch-linux/README.md](arch-linux/README.md) |

> [!NOTE]
> Run the scripts as your normal user, not with `sudo`. They ask for your password when needed.

Each OS folder has a README with every app and tool it installs, with download links, plus what's left to do by hand.

## 📁 What's inside

```text
.
├── .zshrc                      # zsh config (works on macOS and Linux)
├── .gitconfig                  # git user, aliases and defaults
├── .config/
│   ├── git/ignore              # global gitignore
│   └── terminator/config       # Terminator profile (Linux)
├── iterm2_profile/             # iTerm2 preferences (macOS)
├── mac/                        # README + setup.sh (Homebrew)
├── ubuntu/                     # README + setup.sh (apt + snap)
└── arch-linux/                 # README + setup.sh (pacman + yay)
```

The scripts link these files into your home folder, so editing `~/.zshrc`
edits the repo copy. Commit and push to keep your machines in sync.

## ⚡ Git aliases

| Alias | Does |
| --- | --- |
| `git c "msg"` | Stage everything and commit |
| `git s` | Short status |
| `git l` | Pretty one-line log |
| `git amend` | Stage everything and amend the last commit |
| `git bn <name>` | Create and switch to a new branch |
| `git bd <name>` | Delete a local branch |
| `git bdr <name>` | Delete a remote branch |
| `git br <name>` | Rename the current branch |
| `git setpush <remote> <branch>` | Push and set upstream |
| `git t <tag>` | Create an annotated tag |
| `git count <text>` | Count commits per author matching a message |

## 🔐 Secrets

Nothing private is committed. `.zshrc` loads `~/.zshrc.local` if it exists,
and the setup scripts create an empty one (with `chmod 600`):

```bash
# ~/.zshrc.local  (not tracked)
export NPM_TOKEN=...
```

SSH keys and `gh auth login` are set up by hand on each machine.

## 🎨 GNOME theme (Linux)

- Extension: [User Themes](https://extensions.gnome.org/extension/19/user-themes/)
- GTK theme: [opendesktop.org/p/1013698](https://www.opendesktop.org/p/1013698/)
- Icon theme: [gnome-look.org/p/1296407](https://www.gnome-look.org/p/1296407/)

## 🍴 Using it yourself

Feel free to fork it. Before running a script, change:

1. `.gitconfig`: your name and email, and remove the `includeIf` block
2. `.zshrc`: the aliases under `# ==== ALIASES ====` are for my projects
3. The package lists at the top of each `setup.sh`

## 📄 License

[MIT](LICENSE)
