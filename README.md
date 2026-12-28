# Dotfiles

Personal dotfiles configuration managed with [chezmoi](https://chezmoi.io/). Cross-platform support for macOS and Linux with automatic tool installation and XDG Base Directory compliance.

## Features

- 🍎 **Cross-platform**: Works on macOS (Apple Silicon) and Fedora Linux
- 🚀 **One-liner installation**: one question (machine profile), then smart defaults
- 📁 **XDG compliant**: Follows XDG Base Directory Specification
- 🎨 **Modern shell**: Modular zsh without a framework: Starship prompt, fzf-tab, autosuggestions, syntax highlighting
- ⚡ **Fast startup**: ~0.1s (cached completions and Starship init, no framework)
- 🛠 **Modern CLI tools**: fzf, zoxide, ripgrep, fd, bat, eza, delta, direnv, atuin
- 🐈 **One theme everywhere**: Catppuccin Mocha in Orca, Starship, fzf, bat, delta, eza, lazygit, atuin and yazi
- 🟢 **Node.js via fnm**: auto-switches version on `cd` (`.nvmrc` / `.node-version`)
- 🔧 **Package management**: Automatic Homebrew installation with curated package list
- 🔒 **Secrets**: Bitwarden + macOS Keychain + direnv, no plain-text secrets in `.envrc` files
- 🗑 **Safe deletes**: `rm` moves files to the macOS Trash

## Prerequisites

- **macOS**: Command Line Tools (`xcode-select --install`)
- **Linux**: `curl` or `wget` installed

## Quick Install

### One-liner Installation (Recommended)

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply driosalido/dotfiles-ng
```

This will:
- Install chezmoi automatically
- Apply all dotfiles configurations
- Install Homebrew and packages
- Set up the complete development environment

### Alternative Installation

```bash
# Install chezmoi first
brew install chezmoi            # or: sh -c "$(curl -fsLS get.chezmoi.io)"

# Then apply dotfiles
chezmoi init --apply driosalido/dotfiles-ng
```

## What Gets Installed

First run will:
1. 🍺 **Install Homebrew** (if not present) for package management
2. 📦 **Install packages** declared in `.chezmoidata/packages.yaml` (base + profile layer): git, gh, fzf, zoxide, ripgrep, fd, bat, eza, delta, neovim, direnv, fnm, uv, starship, atuin, bitwarden-cli (only tools this configuration uses) (on Fedora, packages come from `dnf`)
3. 🔤 **Install MesloLGS Nerd Font** for prompt icons and symbols
4. 🏠 **Configure shell environment**:
   - Starship prompt (two lines, transient prompt, git/kube/gcloud context)
   - fzf-tab (Tab completion menu in fzf, with previews)
   - zsh-autosuggestions (green suggestions as you type)
   - zsh-syntax-highlighting (command coloring)
   - Advanced autocompletion with menus and colors
   - FZF integration for fuzzy searching
5. ⚙️ **Configure development tools**: Git config and global gitignore, gh, neovim, direnv
6. 🍏 **Apply macOS settings** (Finder and system defaults, `run_once_macos-settings.sh`)

## Post-Installation

1. **Restart your terminal** for all changes to take effect
2. **Configure your terminal font** to "MesloLGS NF" for proper icons
3. **Customize the prompt** in `~/.config/starship.toml` (managed as `dot_config/starship.toml.tmpl`).
   Machine-local kube context rules (e.g. work clusters) go in the unmanaged
   `~/.config/starship/contexts.local.toml`, included on `chezmoi apply`
4. **Orca** (manual): download the latest macOS zip from its GitHub releases (`stablyai/orca`) and move `Orca.app` to `/Applications`; it updates itself. Do not use the `orca` Homebrew cask, which is an unrelated app.
5. **AI agents** (optional): install Claude Code with its native installer
   (`curl -fsSL https://claude.ai/install.sh | bash`, it updates itself) and open it once,
   then `gh auth login` (no `gh auth setup-git`: the git config already uses gh for GitHub)
   and, with the `personal` profile, add this machine's SSH key to GitHub (your own repositories
   go over SSH there; `ssh-add` it first if its file name is not a default one),
   and clone your agents config repo; its `sync` reads this machine's
   profile (`personal` / `work` / `mixed`) to decide which skills go where.
6. **Secrets** (optional): `bw login` and `secrets sync` (see [Secrets](#secrets))

## Customization

`chezmoi init` asks once for the **machine profile** and keeps the answer in this machine's
chezmoi config:

| Profile | For | Git email | Private layer |
|---|---|---|---|
| `personal` | personal machine | personal | its personal part |
| `work` | work-only machine | asked once (`Work git email`) | its work part |
| `mixed` | both worlds on one machine | personal | both parts |

The private layer (a private repo, applied with its own chezmoi instance) holds what cannot be
public: hosts, IPs, work rules. It reads the profile from this config; each apply reminds you
while it is missing.

Templates use `uses_personal` / `uses_work`. Other tools can read the profile too (e.g. an
agents config sync). Per-machine git overrides: `~/.config/git/config.local` (not managed).
- **Secrets**: Bitwarden CLI + macOS Keychain, always installed

Without a terminal (scripts, CI), answer the prompt on the command line:
```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --promptChoice "Machine profile=work" --promptString "Work git email=you@example.com" driosalido/dotfiles-ng
```

To change the profile later, edit `profile` in the machine config (`chezmoi edit-config`;
the prompt is only asked once), then run `chezmoi init` and `chezmoi apply` (and `chezmoi-private init` for the private layer).

## Shell Layout

`~/.zshrc` only sources `~/.config/zsh/zshrc`, which loads the modules in this order:

| Directory | Contents |
|---|---|
| `bootstrap/` | Homebrew, XDG base dirs |
| `config/` | completion styles, history, options, direnv |
| `frameworks/` | `core.zsh`: `compinit`, key bindings, fzf-tab, autosuggestions, Starship, terminal title |
| `env/` | exports and PATH (deduplicated), Node via fnm, LM Studio |
| `ui/` | aliases, functions, fzf, zoxide, kubectl |
| `local/` | not managed by this repo: machine-specific `*.zsh` files and the private profile layer drop modules here |
| `late/` | zsh-syntax-highlighting (must load after every widget) |

Installers that append lines to `~/.zshrc` should have them moved into a module.

## Key Features & Usage

### Modern Shell Experience
- **Smart suggestions**: Type any command and see green suggestions from your history
- **History search**: `Ctrl+R` opens atuin (fuzzy, filter by directory/repo/session, exit codes); `Ctrl+R` again cycles filters; Enter puts the command on the line
- **Fuzzy search**: `Ctrl+T` files, `Alt+C` directories (fzf)
- **Smart navigation**: `z <directory>` jumps to frequently used directories
- **Better commands**: `ls`/`ll`/`la`/`lt` → `eza`, `cat` → `bat`, `kubectl`/`k` → `kubecolor`
- **Git aliases**: in the git config (`git st`, `git co`, `git cleanup`…)
- **Safe deletes**: `rm` moves files to the Trash (`rm -rf` works); real removal: `command rm`
- **Prompt**: git branch/status (also in repos with relative worktrees; `(wt)` marks a
  linked worktree), kube context and gcloud project (prod in red), transient prompt
- **Tab completion**: fzf menu with previews (fzf-tab); `**<Tab>` still does fzf file search
- **`ls`** → eza, translating `ls` sort flags (`-t`, `-S`, `-r`, `-tc`, `-tu`); real ls: `command ls`
- **Node.js**: `fnm install <ver>`, `fnm default <ver>`; switches automatically on `cd`
- **Files**: `y` opens yazi (previews; `cd`s to where you quit); `ll`/`la`/`lt` with icons
- **Docs**: `man` and `help <cmd>` rendered by bat
- **Orca terminal**: import `~/.config/orca/catppuccin-mocha.ghostty` once
  (Settings > Terminal > Import Ghostty config) for the same colours and Nerd Font

### Daily Workflow
```bash
# Update your dotfiles
chezmoi update

# Add a new file to management
chezmoi add ~/.gitconfig

# Edit a managed file
chezmoi edit ~/.zshrc

# View what would change
chezmoi diff

# Apply changes
chezmoi apply
```

The zsh plugins and Starship come from Homebrew (`brew upgrade`) or dnf on Fedora;
fzf-tab on Linux is a chezmoi external (`chezmoi apply -R` to refresh).

## Secrets

Project secrets live in Bitwarden (source of truth), cached in the macOS Keychain and loaded
by direnv with `use keychain_env <name>`. CLI: `secrets`. Full guide:
[docs/secrets.md](docs/secrets.md).

## Troubleshooting

### Installation Issues

If you encounter any issues during installation:

1. **Clean install** (first push or back up any local changes in `~/.local/share/chezmoi`;
   this deletes them):
```bash
rm -rf ~/.local/share/chezmoi ~/.config/chezmoi
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply driosalido/dotfiles-ng
```

2. **Check prerequisites**: Ensure Command Line Tools are installed on macOS

### Common Issues

**Font icons not showing correctly:**
1. Set your terminal font to a Nerd Font ("MesloLGS Nerd Font" / "MesloLGS NF")
2. Restart your terminal after font installation

**Autosuggestions not visible:**
- They appear in green as you type
- Press `→` (right arrow) to accept the full suggestion
- Press `Ctrl+→` to accept just one word

**History search (Ctrl+R) not working:**
- Ctrl+R is atuin: restart the terminal after installation and check `atuin --version`

**Completion missing for a newly installed tool:**
- The completion dump rebuilds automatically when an `fpath` directory changes; to force it:
  `rm ~/.cache/zsh/zcompdump-*` and open a new shell

**Slow shell startup:**
- Measure with `for i in 1 2 3; do /usr/bin/time zsh -lic exit; done` (expected ~0.1s)
- Prompt modules: `starship timings`

## What's Next

- Fedora: install zsh and the tools without a dnf package (fnm, uv, lazygit, yazi, gitleaks)
- Linux support for `keychain_env` secrets

## Contributing

Feel free to fork and adapt this configuration for your needs. The modular structure makes it easy to add or remove components.
