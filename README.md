# dotfiles

> "More signal, less noise."

Cross-platform personal dev environment for macOS and Ubuntu/DevContainers.

```bash
curl -fsSL https://raw.githubusercontent.com/apyrkh/dotfiles/main/bootstrap.sh | bash
```

Flat, 3-tier pipeline: **root entrypoints -> `scripts/` -> symlinks**. No
frameworks, no Brewfile — every script is plain `bash` you can read top to
bottom.

## Architecture

```text
.
├── install.sh                 # Tier 1: base CLI layer (any machine)
├── install-mac-work.sh        # Tier 2: install.sh + macOS work GUI apps, Docker & media tools
├── install-mac-home.sh        # Tier 3: install-mac-work.sh + personal apps & games
├── scripts/
│   ├── install-mac.sh         # brew install: CLI tools & runtimes
│   ├── install-ubuntu.sh      # apt-get + curl installers (DevContainers/Ubuntu)
│   ├── install-common.sh      # platform-independent: Bun, Node.js, Playwright Chromium, AI CLIs, oh-my-zsh
│   └── symlinks.sh            # links zsh, neovim, wezterm, git, AI rules & skills into $HOME
└── home/                      # tracked dotfiles/config that get symlinked
```

Each tier is a strict superset of the previous one — and `source`s the tier below it.

## Quick start

```bash
git clone https://github.com/apyrkh/dotfiles ~/.dotfiles && cd ~/.dotfiles

./install.sh           # any machine: CLI tools + symlinks
./install-mac-work.sh  # macOS work laptop
./install-mac-home.sh  # macOS personal machine
```

All scripts use `set -euo pipefail` and are safe to re-run. `symlinks.sh`
backs up any conflicting file once to `~/.dotfiles_backup-<timestamp>`, and
removes symlinks for paths this repo no longer manages.

Linux support is scoped to Ubuntu — `install.sh` refuses to run on other
distributions rather than failing halfway through an `apt-get` call.

## First run

Everything below needs a human — logins, or a one-time setup command the
installer can't do for you.

```bash
agy             # sign in on first run
claude          # /login on first run
codex login
copilot         # /login on first run
gh auth login
```

## Git

```bash
ssh-keygen -t ed25519 -C "your_email@example.com" -f ~/.ssh/id_ed25519_personal
ssh-add ~/.ssh/id_ed25519_personal
```

Identity is picked by remote URL, so it does not matter where a repo is cloned.
`~/.gitconfig` sets the name and no email. Emails come from untracked files:

```gitconfig
# ~/.gitconfig.local (untracked)

# General rules first, specific last: the last value wins.
[includeIf "hasconfig:remote.*.url:git@github*:*/**"]
  path = ~/.gitconfig.personal
[includeIf "hasconfig:remote.*.url:https://github.com/**"]
  path = ~/.gitconfig.personal
[includeIf "hasconfig:remote.*.url:git@github*:<ORG>/**"]
  path = ~/.gitconfig.org
[includeIf "hasconfig:remote.*.url:https://github.com/<ORG>/**"]
  path = ~/.gitconfig.org

# Work org uses its own SSH key: "github-org" is a Host alias in ~/.ssh/config.
[url "git@github-org:<ORG>/"]
  insteadOf = git@github.com:<ORG>/
```

```gitconfig
# ~/.gitconfig.org (untracked)
[user]
  name = <NAME>    # only if it differs from the default
  email = <EMAIL>
```

Example: config files in the order Git reads them (the last value wins):

```text
~/.gitconfig
├── name, useConfigOnly
├── ~/.gitconfig.local
│   ├── any GitHub repo  → ~/.gitconfig.personal   (tracked, no-reply)
│   ├── any Bitbucket    → ~/.gitconfig.bitbucket  (own rule, not shown)
│   └── GitHub <ORG>     → ~/.gitconfig.org
└── own GitHub repos     → ~/.gitconfig.personal

<repo>/.git/config       wins over everything
```

A repo without a matching remote has no email, so git refuses to commit.
Add the remote first, or set `user.email` in that repo.

## AI CLIs

`home/AGENTS.md` holds the global rules for every AI CLI. `symlinks.sh` links it
to the path each tool reads:

- Antigravity (`agy`): `~/.gemini/AGENTS.md`
- Claude Code: `~/.claude/CLAUDE.md`
- Codex: `~/.codex/AGENTS.md`
- Copilot CLI: `~/.copilot/copilot-instructions.md`

For Claude Code it also links `statusline.js` and the tracked skills. Two things
stay machine-specific and untracked:

```json
// ~/.claude/settings.json
{ "statusLine": { "type": "command", "command": "node /Users/<USER>/.claude/statusline.js" } }
```

```bash
# ~/.claude.json (MCP servers)
claude mcp add --transport http --scope user context7 https://mcp.context7.com/mcp
```

## Docs

- [Storage layout](docs/storage.md)
- [Browsers](docs/browsers.md) — Safari vs Chrome roles, bookmarks
- [tldr notes](docs/tldr/) — quick usage examples for installed CLI tools
