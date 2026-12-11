# macOS setup

Everything I use on my Mac, and a script to set up a new one.

## Quick start

```bash
git clone git@github.com:luanpanno/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
./mac/setup.sh
```

`setup.sh` will:

1. Install the Xcode Command Line Tools and [Homebrew](https://brew.sh)
2. Install the CLI tools and apps listed below with `brew` / `brew --cask`
3. Install [Oh My Zsh](https://ohmyz.sh), [nvm](https://github.com/nvm-sh/nvm) (+ Node 24), [bun](https://bun.sh), [uv](https://docs.astral.sh/uv/) and [Claude Code](https://claude.com/claude-code)
4. Symlink `.zshrc`, `.gitconfig` and `.config/git/ignore` from this repo into `$HOME` (existing files are backed up to `~/.dotfiles-backup/<date>/`)
5. Create an empty `~/.zshrc.local` for secrets
6. Point iTerm2 at the preferences in [`iterm2_profile/`](../iterm2_profile)

It's safe to run more than once.

### Secrets

No tokens or keys live in this repo. `.zshrc` sources `~/.zshrc.local` if it
exists, so put things like `NPM_TOKEN` or API tokens there. SSH keys
(`~/.ssh`) and `gh` auth must be set up by hand.

## Apps

| App | What for | Download | Installed by `setup.sh` |
| --- | --- | --- | --- |
| iTerm2 | Terminal | https://iterm2.com | ✅ |
| Visual Studio Code | Editor | https://code.visualstudio.com | ✅ |
| DBeaver | Database client | https://dbeaver.io/download | ✅ |
| Bruno | API client | https://www.usebruno.com/downloads | ✅ |
| Google Chrome | Browser | https://www.google.com/chrome | ✅ |
| 1Password | Password manager | https://1password.com/downloads/mac | ✅ |
| Claude | AI assistant | https://claude.ai/download | ✅ |
| ChatGPT | AI assistant | https://openai.com/chatgpt/desktop | ✅ |
| Figma | Design | https://www.figma.com/downloads | ✅ |
| Slack | Chat | https://slack.com/downloads/mac | ✅ |
| Discord | Chat | https://discord.com/download | ✅ |
| WhatsApp | Chat | https://www.whatsapp.com/download | ✅ |
| Spotify | Music | https://www.spotify.com/download/mac | ✅ |
| Logi Options+ | Logitech mouse/keyboard settings | https://www.logitech.com/software/logi-options-plus.html | ✅ |
| Logi Tune | Logitech headset/webcam settings | https://www.logitech.com/software/logi-tune.html | ❌ manual |
| Pages | Documents | https://apps.apple.com/app/pages/id409201541 | ❌ App Store |
| Keynote | Presentations | https://apps.apple.com/app/keynote/id409183694 | ❌ App Store |
| Numbers | Spreadsheets | https://apps.apple.com/app/numbers/id409203825 | ❌ App Store |
| Epson Software | Printer drivers | https://epson.com/Support/sl/s | ❌ manual |
| Gingerbrew | My own app | — | ❌ build from source |

## Command line tools (Homebrew)

| Package | What for |
| --- | --- |
| [git](https://git-scm.com), [gh](https://cli.github.com) | Version control, GitHub CLI |
| [vim](https://www.vim.org) | Editor |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder |
| [parallel](https://www.gnu.org/software/parallel) | Run jobs in parallel |
| [neofetch](https://github.com/dylanaraps/neofetch), [cmatrix](https://github.com/abishekvashok/cmatrix) | Fun stuff |
| [spaceship](https://spaceship-prompt.sh) | Zsh prompt |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Fish-like suggestions in zsh |
| [awscli](https://aws.amazon.com/cli) | AWS CLI |
| [node](https://nodejs.org), [yarn](https://yarnpkg.com) | JavaScript (day-to-day Node comes from nvm) |
| [openjdk@17](https://openjdk.org), [gradle](https://gradle.org) | Java / Android builds |
| [postgresql@18](https://www.postgresql.org), [postgis](https://postgis.net), [pgvector](https://github.com/pgvector/pgvector) | Database |
| [redis@6.2](https://redis.io) | Cache |

Casks: `zulu@8` (Java 8), `android-commandlinetools`, `android-platform-tools`.

## Other tools (installed by script, not Homebrew)

- [Oh My Zsh](https://ohmyz.sh)
- [nvm](https://github.com/nvm-sh/nvm) — default Node is 24
- [bun](https://bun.sh)
- [uv](https://docs.astral.sh/uv/)
- [Claude Code](https://claude.com/claude-code)
