# My Awesome Dotfiles

A collection of configuration files for my personal development environment.

## About These Dotfiles

These dotfiles represent my curated setup for native/WSL Ubuntu (see my repo devenv) and Archlinux (using Omarchy 4.x "Quattro").
I am primarily working in web development and AI. Preferred tools for CLIs/scripts are bash, python and go.
My goal is to maintain a consistent and productive environment across my machines with minimal friction and mouse usage. I believe in keyboard first, sensible defaults and powerful CLI tools.


## Features

### Core workflow
* **Zsh**: My primary shell
* **Vim/Neovim**: customised (mostly inspired by theprimeagen), usage for short edits, quick script creation etc.
* **VSCode**: mostly for feature richness and debugging tooling, however, operated and customized with (vim) hotkeys to reduce mouse usage
* **Tmux**: session (one per project) and window management, tmux-sessionizer with git worktree support
* **Git**: personalized for easier commits and branch management
* **Mise**: global and project specific tool, env and task automation setup

### AI tooling
* **Claude Code**: slash commands, hooks, skills and settings for AI-assisted development
* **Pi**: agent config and custom extensions

### Desktop & window management
* **Hyprland**: tiling compositor bindings and monitor setup
* **GlazeWM**: tiling window manager for Windows
* **Mouseless**: keyboard-driven navigation
* **PipeWire**: reconnects Chrome's audio after PipeWire restarts (see [Troubleshooting](#troubleshooting))

### Terminal & peripherals
* **Alacritty**: terminal emulator config
* **Ghostty**: terminal emulator config
* **Tig**: terminal git UI
* **NuPhy**: custom keyboard layouts for NuPhy Air75

### Scripts & tools
* `dev-env` / `dev-env-omarchy`: Scripts to purge old and copy new dotfiles into respective directories
* `tmux-sessionizer`: project session launcher with git worktree support
* `claude-scratch`: open Claude Code's throwaway scripts from the shell, tmux or nvim
* Utility scripts: `timer`, `myip`, `cpwd`, `browser`
* **Other tools**: `fzf`, `bat`, `fd`, `ripgrep`
* **Cheatsheet**: quick reference for hotkeys and shortcuts (`cheatsheet.md`)


## Setup

1. Ensure you have a **backup** of all your configurations.
2. Clone the repository
```bash
git clone <your-fork-url> [path-to-folder]/dotfiles
export DEV_ENV="[path-to-folder]/dotfiles"
cd $DEV_ENV
```
3. **Personalize** — copy the example config and fill in your values:
```bash
cp dotfiles.local.conf.example dotfiles.local.conf
# Edit dotfiles.local.conf with your name, paths, etc.
```
4. Set up git identity and SSH signing files (not tracked in this repo):
```bash
# ~/.gitconfig-personal
[user]
    name = Your Name
    email = you@example.com
    signingkey = ssh-ed25519 <your-personal-public-key>

# ~/.gitconfig-work (if applicable)
[user]
    name = Your Name
    email = you@work.com
    signingkey = ssh-ed25519 <your-work-public-key>

# ~/.ssh/allowed_signers
you@example.com ssh-ed25519 <your-personal-public-key>
you@work.com ssh-ed25519 <your-work-public-key>
```
SSH keys are managed by 1Password's SSH agent. Generate keys in 1Password, add public keys to GitHub as both **authentication** and **signing** keys.
5. Install Zsh and vim (find offical installation or look at my repo devenv)
6. Run setup script (OBS: read `dev-env` or `dev-env-omarchy` for understanding how the dotfiles will be setup. Edit as required.
```bash
# For generic/WSL environments (use --dry to preview changes)
./dev-env
# For Archlinux (Omarchy) environments (use --dry to preview changes)
./dev-env-omarchy
source ~/.zshrc
```

> **Note (Omarchy 4):** `dev-env-omarchy` assumes Omarchy >= 4.0.0 "Quattro", where
> Hyprland config is Lua. The repo owns `~/.config/hypr/{bindings,monitors,input,looknfeel}.lua`;
> `hyprland.lua` and `autostart.lua` are left Omarchy-managed. The waybar/walker/mako stack
> was replaced by the Quickshell `omarchy-shell` (bar config in `~/.config/omarchy/shell.json`,
> untracked here — start tracking it only if customized).
> Configs Omarchy also owns (ghostty, git) include its packaged copy rather than
> replacing it, and tmux moves to `~/.config/tmux/tmux.conf`. See
> [docs/OMARCHY-4-INTEROP.md](docs/OMARCHY-4-INTEROP.md).

From now you can edit your configurations under `[path-to-folder/dotfiles]` and subsequently execute the setup script and `source ~/.zshrc` on any path.


## Personalization

All personal values live in a single file: **`dotfiles.local.conf`** (gitignored).
Copy `dotfiles.local.conf.example` and fill in your values. Everything else derives from it.

| Variable | Purpose | Default |
|----------|---------|---------|
| `DOTFILES_GIT_NAME` | Your git display name | — |
| `DOTFILES_REPOS_DIR` | Root directory for all repos | `$HOME/repos` |
| `AWS_VAULT_FILE_PASSPHRASE` | aws-vault file backend passphrase | — |


### Shell History Sync (Atuin)

Atuin syncs shell history across machines, encrypted on each machine, through a
self-hosted server on the homelab laptop (set up by the homelab repo's laptop wizard).
The shell rc builds the sync address from `REMOTE_TAILNET` in `dotfiles.local.conf`.

1. Install Atuin and deploy the config:
```bash
# Omarchy
pacman -S atuin && ./dev-env-omarchy
# Debian server with bash only: installs fzf, atuin and bash-preexec, then hooks ~/.bashrc
./dev-env-bash --install
```
2. Set `REMOTE_TAILNET` in `dotfiles.local.conf` and open a new shell.
3. Log in. The homelab wizard registers the account once; password and key are in
   1Password (vault `homelab`, item `atuin`):
```bash
atuin login -u <username>
```
4. Clean existing history (interactive — review each flagged entry):
```bash
atuin-history-scrub
```
5. Import cleaned history:
```bash
atuin import auto
```


## Troubleshooting

### Google Meet (or any Chrome tab) finds no microphone or speakers

Chrome's audio process connects to PipeWire once, when it starts. If PipeWire
restarts while Chrome keeps running, Chrome keeps a dead connection and every
tab loses its devices. Signal and other Electron apps break the same way.
PipeWire can be killed when the USB dock drops out while a USB mic on it is in
use, as happened on 2026-12-08. The bar's mic meter keeps the Blue mic open
all the time.

To check: `pactl list clients | grep application.name` lists no Chrome entry.

**Automatic fix:** `systemd/user/pipewire-pulse.service.d/reconnect-chrome-audio.conf`
(deployed by `dev-env-omarchy` to `~/.config/systemd/user/`) kills the stale
audio processes every time PipeWire's PulseAudio service starts. Chrome starts a
fresh one, connected, the next time a page needs audio. Reload the Meet tab.

**Manual fix:** in Chrome, open the Task Manager with Shift+Esc, end
"Utility: Audio Service" and reload the tab. Or, from a terminal:
```bash
pkill -f audio.mojom.AudioService
```
