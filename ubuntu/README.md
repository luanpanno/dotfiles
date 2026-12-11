# Ubuntu setup

Script and app list to set up a new Ubuntu machine (tested target: Ubuntu
22.04 / 24.04 LTS, amd64, GNOME).

## Quick start

```bash
sudo apt-get install -y git
git clone https://github.com/luanpanno/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
./ubuntu/setup.sh
```

Run it as your normal user; it asks for `sudo` when it needs it.

`setup.sh` will:

1. Update the system and add the apt repositories for GitHub CLI, 1Password and PostgreSQL
2. Install the apt packages, `.deb` apps and snaps listed below
3. Install [Oh My Zsh](https://ohmyz.sh) with the [spaceship](https://spaceship-prompt.sh) prompt and [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), and make zsh the default shell
4. Install [nvm](https://github.com/nvm-sh/nvm) (+ Node 24 and yarn via corepack), [bun](https://bun.sh), [uv](https://docs.astral.sh/uv/) and [Claude Code](https://claude.com/claude-code)
5. Symlink `.zshrc`, `.gitconfig`, `.config/git/ignore` and `.config/terminator/config` from this repo into `$HOME` (existing files are backed up to `~/.dotfiles-backup/<date>/`)
6. Create an empty `~/.zshrc.local` for secrets

It's safe to run more than once. A package that fails to install is reported
and skipped, so one broken package doesn't stop the rest.

### Secrets

No tokens or keys live in this repo. `.zshrc` sources `~/.zshrc.local` if it
exists, so put things like `NPM_TOKEN` there. SSH keys (`~/.ssh`) and `gh`
auth must be set up by hand.

## Apps

| App | What for | Download | Installed via |
| --- | --- | --- | --- |
| Terminator | Terminal | https://gnome-terminator.org | apt |
| Visual Studio Code | Editor | https://code.visualstudio.com | `.deb` |
| Google Chrome | Browser | https://www.google.com/chrome | `.deb` |
| 1Password | Password manager | https://1password.com/downloads/linux | apt (1Password repo) |
| DBeaver | Database client | https://dbeaver.io/download | snap `dbeaver-ce` |
| Bruno | API client | https://www.usebruno.com/downloads | snap |
| Slack | Chat | https://slack.com/downloads/linux | snap |
| Discord | Chat | https://discord.com/download | snap |
| Spotify | Music | https://www.spotify.com/download/linux | snap |
| Flameshot | Screenshots | https://flameshot.org | apt |
| GNOME Tweaks | Desktop tweaks | https://gitlab.gnome.org/GNOME/gnome-tweaks | apt |

Not available for Linux (use the web version): Claude
([claude.ai](https://claude.ai)), ChatGPT ([chatgpt.com](https://chatgpt.com)),
Figma ([figma.com](https://www.figma.com)).

## Command line tools

| Package | What for | Installed via |
| --- | --- | --- |
| [zsh](https://www.zsh.org), [git](https://git-scm.com), [vim](https://www.vim.org) | Shell, version control, editor | apt |
| [gh](https://cli.github.com) | GitHub CLI | apt (GitHub repo) |
| [fzf](https://github.com/junegunn/fzf), [parallel](https://www.gnu.org/software/parallel) | Fuzzy finder, parallel jobs | apt |
| [neofetch](https://github.com/dylanaraps/neofetch), [cmatrix](https://github.com/abishekvashok/cmatrix) | Fun stuff | apt |
| [awscli](https://aws.amazon.com/cli) | AWS CLI | snap |
| build-essential, [OpenJDK 17](https://openjdk.org) | Compilers, Java | apt |
| [PostgreSQL 18](https://www.postgresql.org) + [PostGIS](https://postgis.net) + [pgvector](https://github.com/pgvector/pgvector) | Database | apt (PGDG repo) |
| [Redis](https://redis.io) | Cache | apt |
| Fira Code | Terminal font | apt |
| [nvm](https://github.com/nvm-sh/nvm), Node 24, yarn | JavaScript | script |
| [bun](https://bun.sh), [uv](https://docs.astral.sh/uv/), [Claude Code](https://claude.com/claude-code) | Runtimes / tools | script |

## GNOME theme (manual)

- Gnome extension -> https://extensions.gnome.org/extension/19/user-themes/
- GTK theme -> https://www.opendesktop.org/p/1013698/
- Icons theme -> https://www.gnome-look.org/p/1296407/
