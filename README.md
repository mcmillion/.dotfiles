# Dotfiles

Personal dotfiles repository managed with GNU Stow.

## Tools Configured

This repository contains configuration for the following tools:

### Development Environment
- **Neovim** - Modern text editor with extensive Lua-based configuration
  - LSP support, autocompletion, syntax highlighting
  - Plugins: Copilot, Fugitive, fzf-lua, Treesitter, and more
- **Herdr** - Agent-aware terminal multiplexer for managing AI coding agents
  - Custom prefix (Ctrl+A), pane navigation, workspace management
- **Starship** - Fast shell prompt with Git integration
- **asdf** - Version manager for multiple runtime versions
  - Configured with default packages for Ruby, Node.js, and Python

### Package Management
- **Homebrew** - Package manager with Brewfile for reproducible installs

### Utilities
- **EditorConfig** - Consistent coding styles across editors
- **Claude** - AI assistant configuration
- **fzf** - Command-line fuzzy finder
- **ripgrep** - Fast text search tool
- **zoxide** - Smart directory jumper
- **btop** - Resource monitor themed to match the terminal
- **Git** - Version control with LFS support

### Applications (via Homebrew Cask)
- **Ghostty** - GPU-accelerated terminal emulator
- **WezTerm** - Terminal on Windows (ridley), opens straight into herdr
- **Raycast** - Productivity launcher

## Setup Instructions

These dotfiles run on both macOS and Linux. See [Platform Notes](#platform-notes)
for how the mac/Linux split works.

### Prerequisites

Install Homebrew if you haven't already (same command on macOS and Linux):

```bash
/bin/bash -c "$(curl -fsSL \
  https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

On Linux this installs to `/home/linuxbrew/.linuxbrew`; on macOS to
`/opt/homebrew`. The shell config detects this automatically per OS.

### Installation

1. Install GNU Stow:

```bash
brew install stow
```

2. Clone this repository:

```bash
git clone https://github.com/your-username/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

3. Install packages from Brewfile:

```bash
brew bundle --file=homebrew/Brewfile
```

4. Stow configurations. Only stow what a given machine needs.

Shared (both macOS and Linux):

```bash
# ~/.local/bin must exist as a real directory BEFORE stowing `bin`, or stow
# folds the whole dir into a single symlink and installers (uv, claude,
# pip --user, ...) then write straight into this repo. Pre-creating it makes
# stow use per-file symlinks instead.
mkdir -p ~/.local/bin

stow zsh nvim starship asdf homebrew editorconfig \
  ripgrep yazi lazygit lazydocker ghostty ruby presenterm bin

# These tools write runtime state next to their config. --no-folding links
# the files instead of the directory, so that state stays out of this repo.
stow --no-folding claude herdr hunk

# Git requires --dotfiles flag to properly link .gitignore
stow --dotfiles git
```

macOS only:

```bash
stow karabiner   # keyboard remapping (macOS-only)
```

Linux: skip `karabiner` (macOS-only).

Windows (ridley): there is no GNU Stow, so `stow.ps1` stands in for
`stow --no-folding`. It needs Developer Mode on (unprivileged symlinks). Only
`claude` and `wezterm` are stowed there:

```powershell
.\stow.ps1 claude wezterm      # link
.\stow.ps1 -D wezterm          # unlink
```

5. Reload your shell or start a new terminal session to apply changes.

### Managing Configurations

To add a new configuration:
```bash
# Create new directory and add config files
mkdir new-tool
# Add your config files to new-tool/
stow new-tool
```

To remove a configuration:
```bash
stow -D tool-name
```

To restow (useful after making changes):
```bash
stow -R tool-name
```

## Platform Notes

The config targets macOS and Linux from one shared base, splitting only where
the OS genuinely differs.

- **Shell split.** `~/.zshrc` and `~/.zprofile` are shared. Each sources a
  per-OS fragment (`.zshrc.darwin`/`.zshrc.linux`,
  `.zprofile.darwin`/`.zprofile.linux`) chosen by `uname`. Brew prefix and
  macOS-only system aliases live in those fragments. Both fragments are stowed everywhere; the base picks one at
  runtime. Per-host (not per-OS) differences are handled with ad-hoc hostname
  conditions when needed.
- **GNU coreutils everywhere.** The macOS fragment puts
  `coreutils/libexec/gnubin` on `PATH` so `ls`, `dircolors`, etc. behave the
  same as Linux. Colors come from `dircolors`/`LS_COLORS`, not BSD `LSCOLORS`.
- **Brewfile.** One file. macOS-only formulae and all casks are wrapped in
  `if OS.mac?`, so `brew bundle` is safe to run on Linux (casks are unsupported
  by Linux brew).
- **Git signing.** Each machine has one on-disk key at `~/.ssh/id_ed25519`,
  used for SSH, GitHub, and commit signing. `git/.gitconfig` names no key;
  each machine sets `user.signingkey` (absolute path to that key) and
  `gpg.ssh.program = ssh-keygen` in `~/.config/git/local.config`, which the
  shared config includes. `~/.ssh/config` sets `IdentityAgent none` so no
  agent is involved. `git/.allowed_signers` lists every machine's key, plus
  retired ones so old commits still verify.
- **Windows.** Not a full target: no Homebrew, zsh, or GNU Stow. `stow.ps1`
  links each file of a package into `$HOME` (always per-file, like
  `stow --no-folding`), skips conflicts instead of overwriting, and takes `-D`
  to unlink. Packages keep the same `$HOME`-mirroring layout as everywhere
  else, so a package works with either tool.
- **herdr.** Cross-platform; installed via the shared Brewfile. `~/.zshrc`
  auto-launches/attaches herdr for interactive shells, skipping when already
  inside herdr (`$HERDR_ENV`), in VS Code's terminal, or when herdr is
  absent.
