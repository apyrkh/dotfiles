# Dotfiles

Personal macOS and Ubuntu development environment. macOS is the primary local target; Ubuntu supports Dev Containers and headless remote environments. Philosophy: minimalism, terminal-centric, purpose-driven.

## Deployment

Flat, 3-tier pipeline, wired as a cascading `source` chain: each tier sources the one below it in the same shell.
The `files=()` array in `scripts/symlinks.sh` is the source of truth for managed paths — don't duplicate it here.

## Structure

- `home/` — deploy root; everything under it mirrors `~/` and is what `scripts/symlinks.sh` symlinks. The repo root (this file, `docs/`, `install.sh`, `README.md`) is repo meta, never deployed.
- `home/AGENTS.md` — global rules for all AI CLIs, the only real copy. Not deployed to `~/AGENTS.md`: `.claude/CLAUDE.md`, `.codex/AGENTS.md`, `.copilot/copilot-instructions.md` and `.gemini/AGENTS.md` (Antigravity) under `home/` are relative symlinks to it
- `home/.config/nvim/lua/` — Neovim config; plugin specs live in `plugins/` by category (see below)
- `home/.config/zsh/scripts/` — shell utility scripts
- `home/.claude/` — global Claude Code config (`CLAUDE.md`, `statusline.js`, tracked `agents/`, tracked `skills/`), tracked **per-entry**, not as a whole directory — the rest of `~/.claude/` (settings.json, keybindings.json, hooks/, vendor agents/skills) is machine state or third-party installs and stays untracked
- `scripts/` — `install-mac.sh`/`install-ubuntu.sh` (per-platform package installers), `install-common.sh` (installers that are identical everywhere: oh-my-zsh, Claude Code, agy — put anything platform-independent here rather than in both platform scripts) and `symlinks.sh` (idempotent linking; its `obsolete=()` array prunes links this repo no longer manages)
- `tests/` — bootstrap smoke tests; `tests/docker/Dockerfile` is the disposable Ubuntu image (CI builds it, `docker run` it for an interactive shell); never test provisioning against the local home
- `docs/storage.md` — storage layout notes
- `docs/tldr/` — one short usage-notes file per installed CLI tool, linked from README's Docs section. `docs/tldr/README.md` is the entry point: it holds any routing table across multiple tldr files (e.g. "which tool for which task"), so both a human and Claude can find the right file without opening every one.

## Key Conventions

- **No machine-specific secrets in repo.** Git emails live in `~/.gitconfig.local` (not tracked); the only tracked one is the public GitHub no-reply address in `home/.gitconfig.personal`. Machine-specific Zsh overrides go in `~/.zshrc.local` (not tracked).
- **Nvim plugins** are organized in `lua/plugins/` by category: `ai`, `code`, `editor`, `files`, `navigation`, `ui`, `vcs`, `workflow`.
- **Neovim-only tooling** (LSP servers, `conform.nvim` formatters like `prettierd`/`pgformatter`) is installed by Mason from inside `home/.config/nvim/lua/plugins/code.lua`, not by `scripts/install-mac.sh`/`scripts/install-ubuntu.sh` — it's cross-platform already and shouldn't be duplicated per-OS. `mason-tool-installer`'s own `VimEnter` auto-install races the plugin's own lazy-load, so `code.lua` calls `check_install()` itself right after `setup()`.
- **CI** (`.github/workflows/bootstrap.yml`) builds the full Ubuntu bootstrap in Docker. It ignores `home/.config/nvim/**`, `docs/**` and `**.md` on purpose — Neovim config changes are frequent and can't break the installer; use "Run workflow" to check them on demand.
- **Tiers:** `install.sh` is the base CLI tier (any machine, incl. Ubuntu/Dev Container via `scripts/install-ubuntu.sh`). `install-mac-work.sh` runs `install.sh` then installs macOS work GUI apps, Docker/Colima and media CLI tools via plain `brew install`. `install-mac-home.sh` runs `install-mac-work.sh` then installs personal apps and games, also via `brew install`. No Brewfile — package names live directly in each script as flat arrays, grouped with `# === category ===` comments.
- **README.md structure:** `## Architecture`, `## Quick start` and `## First run` (manual logins) come first, then one `##` section per topic (Git, AI CLIs), then `## Docs`. Tool cheat sheets go in `docs/tldr/`, not in the README.
- **Claude Code agents and skills** are tracked per entry under `home/.claude/agents/` and `home/.claude/skills/`; add each new entry to `scripts/symlinks.sh`.
- **Claude Code skill names** use `<domain>-<verb>` (e.g. `skill-shape`) so the `/` menu groups them; a single skill covering a whole domain can be just `<domain>` (`media`). User-only skills set `disable-model-invocation: true` to keep their description out of context.
- **Claude Code skills** (`home/.claude/skills/`) must be routers, not the sole holder of a command or decision table. Real content belongs in `docs/tldr/`; a skill only points there. If deleting the skill would lose information a human needs, it's not a router.

## Style

- Minimal — no fluff, no redundant config
- Prefer clarity over cleverness in shell scripts
- Lua for Neovim config; keep plugin specs self-contained
