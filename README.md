# Terminal Dotfiles

Portable copy of the current terminal stack on this machine:

- Fish with Oh My Fish
- tmux
- Alacritty
- Neovim
- Starship prompt
- Fastfetch splash
- JetBrains Mono Nerd Font

The goal is a fresh macOS or Linux machine where you clone this repo, run `./install`, and land in the same terminal environment with the same theme, font, and editor setup.

## What Is Included

- Portable fish config with guarded optional local hooks
- Vendored Oh My Fish framework
- Vendored tmux plugin manager and `tmux-sensible`
- Alacritty Redcell theme plus macOS/Linux-specific configs
- NvChad-based Neovim config with `lazy-lock.json`
- Starship and Fastfetch configs

## Usage

```bash
git clone <your-repo-url>
cd terminal-dotfiles
./install
```

Optional flags:

- `./install --skip-packages`
- `./install --skip-font`
- `./install --skip-nvim-sync`

After install, run `./scripts/smoke-test.sh` if you want a quick verification pass.

## Notes

- macOS uses Homebrew for the CLI toolchain and Alacritty cask.
- Linux uses Homebrew for the CLI toolchain and the native package manager for Alacritty when needed.
- Alacritty is configured to launch `fish -l` directly, so changing your login shell is optional.
- Machine-specific fish customizations belong in `~/.config/fish/local.fish`, created from `~/.config/fish/local.fish.example`.

## Source Machine Baseline

Captured from this machine while building the repo:

- fish `3.7.1`
- tmux `3.5a`
- neovim `0.11.2`
- starship `1.24.2`
- zoxide `0.9.9`
- fzf `0.70.0`
- fd `10.4.2`
- eza `0.23.4`
- bat `0.26.1`
- lazygit `0.60.0`
- fastfetch `2.60.0`
- JetBrains Mono Nerd Font `3.4.0`
