# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal dotfiles repository managed with GNU Stow. Each directory represents a tool configuration that can be independently linked to the user's home directory using Stow.

## Common Commands

### Package Management
```bash
# Install all packages from Brewfile
brew bundle --file=homebrew/Brewfile

# Update packages
brew update && brew upgrade
```

### Stow Operations
```bash
# Link all configurations. Never plain `stow */`: it folds the packages below
# into directory symlinks, and their runtime state then lands in the repo.
stow */ && stow -R --no-folding herdr hunk opencode claude pi

# Link specific tool configuration
stow nvim

# herdr and hunk write runtime state (sockets, logs, session snapshots,
# state.json) next to config.toml, so link the file, never the directory.
# opencode installs plugins (package.json, node_modules, lockfiles) beside
# its config the same way.
stow --no-folding herdr hunk opencode

# Git requires --dotfiles flag to link dot-gitignore as .gitignore
stow --dotfiles git

# Claude requires --no-folding: if ~/.claude is missing, plain stow links the
# whole directory and Claude Code then writes all its runtime state (sessions,
# history, credentials) inside the repo. --no-folding links the files instead.
stow --no-folding claude

# Pi needs --no-folding for the same reason: ~/.pi/agent holds credentials
# (auth.json), sessions, and model cache next to settings.json. Only
# settings.json is linked; Pi rewrites it in place (e.g. lastChangelogVersion),
# which surfaces as repo diffs.
stow --no-folding pi

# Remove/unlink configuration
stow -D tool-name

# Windows (ridley) has no GNU Stow; stow.ps1 is the stand-in. It always links
# per file (like --no-folding) and takes -D to unlink. Run from PowerShell.
.\stow.ps1 claude wezterm

# Re-link after changes
stow -R tool-name
```

## Architecture

### Stow-based Configuration Management
Each tool has its own directory containing the configuration files in the same structure they should appear in `$HOME`. Stow creates symbolic links from the home directory to the dotfiles repository, allowing version control of configurations while keeping them in their expected locations.

### No Runtime State in the Repo
Runtime files (sockets, logs, sessions, caches, lock files, credentials) must
never land in this repo. A `.gitignore` entry is not a fix: it only hides files
that are still being written into the working tree.

- Plain `stow` folds a package into a single directory symlink when the target
  directory does not exist yet, so everything the tool writes next to its
  config ends up here. If a tool writes anything beside its config, stow it
  with `--no-folding` so only the tracked files are linked.
- When adding or stowing a package, check what the tool writes to its config
  directory first, and after stowing confirm `git status --short --ignored`
  shows nothing new once the tool has run.
- If runtime files do show up: `stow -D` the package, create the real
  directory in `$HOME`, move the runtime files there, then
  `stow --no-folding` it. Sockets and open logs survive the move.
- Trade-off: with per-file links, a tool that rewrites its own tracked config
  by replacing the file (btop does) swaps the symlink for a real file and
  drifts from the repo. Leave those packages folded while their directory
  stays free of runtime files.

### Tool Configurations

**Editor & Development**
- `nvim/` - Neovim with Lua-based config, LSP, Treesitter, and plugins
- `editorconfig/` - Consistent coding styles across editors

**Terminal & Shell**
- `zsh/` - Zsh shell configuration (.zshrc, .zprofile)
- `ghostty/` - Ghostty terminal emulator configuration
- `wezterm/` - WezTerm terminal config (`.config/wezterm/wezterm.lua`). Used on
  Windows (ridley) only, stowed with `stow.ps1`; opens straight into herdr
- `herdr/` - Agent-aware terminal multiplexer (Ctrl+A prefix) for AI coding agents
- `starship/` - Cross-shell prompt with Git integration
- `blink/` - Blink Shell (iOS/iPadOS) themes. NOT stowed: Blink installs themes
  by fetching a raw URL from this repo, so files here only need to be committed
  and pushed, never linked

**Session & File Management**
- `yazi/` - Terminal file manager configuration

**Version Control**
- `git/` - Git configuration (.gitconfig, global gitignore via dot-gitignore)
- `lazygit/` - Git TUI configuration
- `hunk/` - Review-first terminal diff viewer; `review` (in bin/) opens the
  working tree diffed against the merge base with the default branch, and the
  `hunk-comments` Claude skill addresses review comments left in a live session
- `gh-dash/` - GitHub PR/issue dashboard (`gh dash` extension); One Dark
  theme, opened from herdr via `prefix+g`

**Search & Navigation**
- `ripgrep/` - Fast text search (.ripgreprc, .ignore)

**Runtime & Language Tools**
- `asdf/` - Version manager with default packages for Ruby, Node.js, Python
- `ruby/` - Ruby development configs (.rubocop.yml, .rspec, .irbrc, .pryrc, .guard.rb)
- `homebrew/` - Brewfile for reproducible package installs

**Presentation**
- `presenterm/` - Terminal markdown slide decks (config + sample deck under `.config/presenterm/`)

**System Utilities**
- `karabiner/` - Keyboard remapping for macOS
- `bin/` - Custom scripts in .local/bin (critique)

**AI Tools**
- `claude/` - Claude Code configuration (global CLAUDE.md, statusline script).
  `~/.claude/settings.json` is deliberately NOT stowed and must stay out of this
  repo: settings differ per machine (model, plugins, permissions), so there is no
  single correct version to sync. Do not propose adding it
- `opencode/` - opencode configuration and theme. Stow with `--no-folding`:
  opencode installs its plugins into the same directory
- `pi/` - Pi coding agent (pi.dev) global settings (`.pi/agent/settings.json`).
  Only settings.json is stowed; auth.json, sessions, and the model cache stay
  out of the repo. Skills are reused from Claude by pointing the `skills` setting
  at `~/.claude/skills` (Pi reads the same SKILL.md format)

## Working with Configurations

When modifying tool configurations:
1. Edit files in the appropriate tool directory
2. Use `stow -R tool-name` to re-link if file structure changes
3. Restart the relevant application or source configuration files

For herdr specifically, use `herdr server reload-config` or `prefix+shift+r` to apply config changes without restarting.
