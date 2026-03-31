#!/usr/bin/env bash
set -euo pipefail

timestamp() {
  date +"%Y%m%d-%H%M%S"
}

info() {
  printf '[INFO] %s\n' "$*"
}

warn() {
  printf '[WARN] %s\n' "$*" >&2
}

die() {
  printf '[ERROR] %s\n' "$*" >&2
  exit 1
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

detect_os() {
  local kernel
  kernel="$(uname -s)"
  case "$kernel" in
    Darwin) printf 'macos\n' ;;
    Linux) printf 'linux\n' ;;
    *) die "Unsupported operating system: $kernel" ;;
  esac
}

linux_package_manager() {
  if command_exists apt-get; then
    printf 'apt\n'
  elif command_exists dnf; then
    printf 'dnf\n'
  elif command_exists pacman; then
    printf 'pacman\n'
  else
    printf 'unknown\n'
  fi
}

run_privileged() {
  if (( EUID == 0 )); then
    "$@"
  elif command_exists sudo; then
    sudo "$@"
  else
    die "sudo is required to run: $*"
  fi
}

ensure_backup_name() {
  local backup_dir="$1"
  local name="$2"
  local candidate="$backup_dir/$name"
  local index=1

  while [[ -e "$candidate" || -L "$candidate" ]]; do
    candidate="$backup_dir/${name}-$index"
    index=$((index + 1))
  done

  printf '%s\n' "$candidate"
}

backup_path() {
  local path="$1"
  local backup_dir="$2"
  local target

  [[ -e "$path" || -L "$path" ]] || return 0

  mkdir -p "$backup_dir"
  target="$(ensure_backup_name "$backup_dir" "$(basename "$path")")"
  mv "$path" "$target"
  info "Backed up $path -> $target"
}

is_symlink_to() {
  local src="$1"
  local dest="$2"

  [[ -L "$dest" ]] && [[ "$(readlink "$dest")" == "$src" ]]
}

ensure_symlink() {
  local src="$1"
  local dest="$2"
  local backup_dir="$3"

  mkdir -p "$(dirname "$dest")"

  if is_symlink_to "$src" "$dest"; then
    return 0
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    backup_path "$dest" "$backup_dir"
  fi

  ln -s "$src" "$dest"
  info "Linked $dest -> $src"
}

remove_if_exists() {
  local path="$1"
  [[ -e "$path" || -L "$path" ]] || return 0
  rm -rf "$path"
}

refresh_common_paths() {
  local prefix

  for prefix in \
    /opt/homebrew/bin \
    /usr/local/bin \
    /home/linuxbrew/.linuxbrew/bin \
    "$HOME/.linuxbrew/bin" \
    "$HOME/.local/bin"
  do
    if [[ -d "$prefix" ]] && [[ ":$PATH:" != *":$prefix:"* ]]; then
      export PATH="$prefix:$PATH"
    fi
  done
}

ensure_homebrew() {
  if command_exists brew; then
    return 0
  fi

  info "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  refresh_common_paths

  if command_exists brew; then
    eval "$(brew shellenv)"
    return 0
  fi

  local brew_bin
  for brew_bin in \
    /opt/homebrew/bin/brew \
    /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew \
    "$HOME/.linuxbrew/bin/brew"
  do
    if [[ -x "$brew_bin" ]]; then
      eval "$("$brew_bin" shellenv)"
      return 0
    fi
  done

  die "Homebrew installation completed but brew was not found in PATH"
}

install_linux_homebrew_prereqs() {
  local pkg_manager
  pkg_manager="$(linux_package_manager)"

  case "$pkg_manager" in
    apt)
      run_privileged apt-get update
      run_privileged apt-get install -y build-essential procps curl file git unzip
      ;;
    dnf)
      run_privileged dnf install -y gcc gcc-c++ make procps-ng curl file git unzip
      ;;
    pacman)
      run_privileged pacman -Sy --noconfirm base-devel procps-ng curl file git unzip
      ;;
    *)
      warn "No supported native Linux package manager found; Homebrew install may fail"
      ;;
  esac
}

install_linux_alacritty() {
  if command_exists alacritty; then
    return 0
  fi

  local pkg_manager
  pkg_manager="$(linux_package_manager)"

  case "$pkg_manager" in
    apt)
      run_privileged apt-get update
      run_privileged apt-get install -y alacritty
      ;;
    dnf)
      run_privileged dnf install -y alacritty
      ;;
    pacman)
      run_privileged pacman -Sy --noconfirm alacritty
      ;;
    *)
      warn "Unable to auto-install Alacritty on this Linux distribution"
      ;;
  esac
}

install_dependencies() {
  local os="$1"

  if [[ "$os" == "linux" ]]; then
    install_linux_homebrew_prereqs
  fi

  ensure_homebrew
  refresh_common_paths
  eval "$(brew shellenv)"

  local brew_packages=(
    fish
    tmux
    neovim
    starship
    zoxide
    fzf
    fd
    eza
    bat
    lazygit
    fastfetch
    node
    ripgrep
    stylua
  )

  info "Installing CLI packages with Homebrew"
  brew install "${brew_packages[@]}"

  if [[ "$os" == "macos" ]]; then
    info "Installing Alacritty cask"
    brew install --cask alacritty
  else
    install_linux_alacritty
    if ! command_exists alacritty; then
      warn "Alacritty was not installed automatically. Install it manually if your distro packages it differently."
    fi
  fi
}

configure_npm_prefix() {
  command_exists npm || return 0

  mkdir -p "$HOME/.local/bin" "$HOME/.local/lib"
  npm config set prefix "$HOME/.local" >/dev/null
}

install_global_node_tools() {
  command_exists npm || return 0

  info "Installing global Node-based editor tooling"
  npm install -g mcp-hub@latest vscode-langservers-extracted >/dev/null
}

install_jetbrains_mono_nerd_font() {
  local os="$1"
  local font_version="3.4.0"
  local url="https://github.com/ryanoasis/nerd-fonts/releases/download/v${font_version}/JetBrainsMono.zip"
  local tmpdir
  local font_dir

  command_exists curl || die "curl is required to install the Nerd Font"
  command_exists unzip || die "unzip is required to install the Nerd Font"

  if [[ "$os" == "macos" ]]; then
    font_dir="$HOME/Library/Fonts"
  else
    font_dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"
  fi

  mkdir -p "$font_dir"

  if [[ -f "$font_dir/JetBrainsMonoNerdFont-Regular.ttf" ]]; then
    info "JetBrains Mono Nerd Font already present"
    return 0
  fi

  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  info "Installing JetBrains Mono Nerd Font ${font_version}"
  curl -fsSL "$url" -o "$tmpdir/JetBrainsMono.zip"
  unzip -oq "$tmpdir/JetBrainsMono.zip" -d "$tmpdir/font"
  find "$tmpdir/font" -type f \( -name '*.ttf' -o -name '*.otf' \) -exec cp {} "$font_dir/" \;

  if [[ "$os" == "linux" ]] && command_exists fc-cache; then
    fc-cache -f "$font_dir" >/dev/null || warn "fc-cache failed; the font may appear after a relogin"
  fi
}

install_vendored_omf() {
  local source_dir="$1"
  local target_dir="$2"
  local backup_dir="$3"
  local marker=".terminal-dotfiles-vendor"

  if [[ -d "$target_dir" && ! -f "$target_dir/$marker" ]]; then
    backup_path "$target_dir" "$backup_dir"
  fi

  remove_if_exists "$target_dir"
  cp -R "$source_dir" "$target_dir"
  remove_if_exists "$target_dir/.git"
  touch "$target_dir/$marker"
  info "Installed vendored Oh My Fish into $target_dir"
}

install_fish_config() {
  local repo_root="$1"
  local config_home="$2"
  local backup_dir="$3"
  local fish_dir="$config_home/fish"
  local managed_marker=".terminal-dotfiles-managed"

  if [[ -e "$fish_dir" && ! -f "$fish_dir/$managed_marker" ]]; then
    backup_path "$fish_dir" "$backup_dir"
  fi

  mkdir -p "$fish_dir"
  touch "$fish_dir/$managed_marker"

  ensure_symlink "$repo_root/config/fish/config.fish" "$fish_dir/config.fish" "$backup_dir"
  ensure_symlink "$repo_root/config/fish/fish_plugins" "$fish_dir/fish_plugins" "$backup_dir"
  ensure_symlink "$repo_root/config/fish/conf.d" "$fish_dir/conf.d" "$backup_dir"
  ensure_symlink "$repo_root/config/fish/functions" "$fish_dir/functions" "$backup_dir"
  ensure_symlink "$repo_root/config/fish/completions" "$fish_dir/completions" "$backup_dir"
  ensure_symlink "$repo_root/config/fish/local.fish.example" "$fish_dir/local.fish.example" "$backup_dir"
}

install_alacritty_config() {
  local repo_root="$1"
  local os="$2"
  local config_home="$3"
  local backup_dir="$4"
  local alacritty_dir="$config_home/alacritty"
  local managed_marker=".terminal-dotfiles-managed"
  local source_file

  if [[ "$os" == "macos" ]]; then
    source_file="$repo_root/config/alacritty/alacritty.macos.toml"
  else
    source_file="$repo_root/config/alacritty/alacritty.linux.toml"
  fi

  if [[ -e "$alacritty_dir" && ! -f "$alacritty_dir/$managed_marker" ]]; then
    backup_path "$alacritty_dir" "$backup_dir"
  fi

  mkdir -p "$alacritty_dir/themes"
  touch "$alacritty_dir/$managed_marker"

  ensure_symlink "$repo_root/config/alacritty/themes/redcell.toml" "$alacritty_dir/themes/redcell.toml" "$backup_dir"
  ensure_symlink "$source_file" "$alacritty_dir/alacritty.toml" "$backup_dir"
}

apply_fish_universal_vars() {
  command_exists fish || {
    warn "fish is not installed yet; skipping universal variable bootstrap"
    return 0
  }

  info "Applying fish universal colors"
  if ! fish -c '
    set -U fish_color_autosuggestion brblack
    set -U fish_color_cancel -r
    set -U fish_color_command blue
    set -U fish_color_comment red
    set -U fish_color_cwd green
    set -U fish_color_cwd_root red
    set -U fish_color_end green
    set -U fish_color_error brred
    set -U fish_color_escape brcyan
    set -U fish_color_history_current --bold
    set -U fish_color_host normal
    set -U fish_color_host_remote yellow
    set -U fish_color_normal normal
    set -U fish_color_operator brcyan
    set -U fish_color_param cyan
    set -U fish_color_quote yellow
    set -U fish_color_redirection cyan --bold
    set -U fish_color_search_match bryellow --background=brblack
    set -U fish_color_selection white --bold --background=brblack
    set -U fish_color_status red
    set -U fish_color_user brgreen
    set -U fish_color_valid_path --underline
    set -U fish_key_bindings fish_default_key_bindings
    set -U fish_pager_color_completion normal
    set -U fish_pager_color_description yellow -i
    set -U fish_pager_color_prefix normal --bold --underline
    set -U fish_pager_color_progress brwhite --background=cyan
    set -U fish_pager_color_selected_background -r
  ' >/dev/null 2>&1; then
    warn "Failed to apply fish universal variables"
  fi
}

bootstrap_nvim() {
  command_exists nvim || {
    warn "nvim is not installed yet; skipping plugin bootstrap"
    return 0
  }

  info "Bootstrapping Neovim plugins"
  if ! nvim --headless "+Lazy! sync" +qa; then
    warn "Neovim bootstrap reported errors. Re-run :Lazy sync inside Neovim after first launch."
  fi
}
