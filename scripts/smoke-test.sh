#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# shellcheck source=scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
FAILED=0

pass() {
  printf '[PASS] %s\n' "$*"
}

fail() {
  printf '[FAIL] %s\n' "$*" >&2
  FAILED=1
}

check_command() {
  local cmd="$1"
  if command_exists "$cmd"; then
    pass "command available: $cmd"
  else
    fail "missing command: $cmd"
  fi
}

check_link() {
  local target="$1"
  local expected="$2"
  if is_symlink_to "$expected" "$target"; then
    pass "symlink ok: $target"
  else
    fail "expected symlink $target -> $expected"
  fi
}

check_command fish
check_command tmux
check_command nvim
check_command starship
check_command zoxide
check_command fzf
check_command fd
check_command eza
check_command bat
check_command lazygit
check_command fastfetch
check_command rg

check_link "$XDG_CONFIG_HOME/omf" "$REPO_ROOT/config/omf"
check_link "$XDG_CONFIG_HOME/tmux" "$REPO_ROOT/config/tmux"
check_link "$XDG_CONFIG_HOME/nvim" "$REPO_ROOT/config/nvim"
check_link "$XDG_CONFIG_HOME/fastfetch" "$REPO_ROOT/config/fastfetch"
check_link "$XDG_CONFIG_HOME/starship.toml" "$REPO_ROOT/config/starship.toml"
check_link "$HOME/.tmux.conf" "$XDG_CONFIG_HOME/tmux/tmux.conf"
check_link "$XDG_CONFIG_HOME/fish/config.fish" "$REPO_ROOT/config/fish/config.fish"
check_link "$XDG_CONFIG_HOME/fish/fish_plugins" "$REPO_ROOT/config/fish/fish_plugins"
check_link "$XDG_CONFIG_HOME/fish/conf.d" "$REPO_ROOT/config/fish/conf.d"
check_link "$XDG_CONFIG_HOME/fish/functions" "$REPO_ROOT/config/fish/functions"
check_link "$XDG_CONFIG_HOME/fish/completions" "$REPO_ROOT/config/fish/completions"

if [[ -f "$XDG_DATA_HOME/omf/.terminal-dotfiles-vendor" ]]; then
  pass "vendored Oh My Fish installed"
else
  fail "vendored Oh My Fish marker missing"
fi

if [[ -f "$XDG_CONFIG_HOME/alacritty/themes/redcell.toml" ]]; then
  pass "Alacritty theme present"
else
  fail "Alacritty theme missing"
fi

if [[ -f "$XDG_CONFIG_HOME/alacritty/alacritty.toml" ]]; then
  pass "Alacritty config present"
else
  fail "Alacritty config missing"
fi

if (( FAILED )); then
  exit 1
fi
