if status is-interactive
    set -g fish_greeting

    if command -sq starship
        starship init fish | source
    end

    if command -sq zoxide
        zoxide init fish | source
    end

    if command -sq fzf
        fzf --fish | source
        set -gx FZF_DEFAULT_OPTS "\
            --color=bg+:#1a2340,bg:#0d1321,spinner:#e53e3e,hl:#e53e3e \
            --color=fg:#94a3b8,header:#e53e3e,info:#22c55e,pointer:#e53e3e \
            --color=marker:#22c55e,fg+:#e2e8f0,prompt:#e53e3e,hl+:#f87171 \
            --color=border:#1e293b,gutter:#0d1321 \
            --border=rounded --margin=1 --padding=1"
    end

    if command -sq fd
        set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
        set -gx FZF_CTRL_T_COMMAND "$FZF_DEFAULT_COMMAND"
        set -gx FZF_ALT_C_COMMAND "fd --type d --hidden --follow --exclude .git"
    end

    if command -sq eza
        alias ls="eza --icons --group-directories-first"
        alias ll="eza -la --icons --group-directories-first --git"
        alias lt="eza --tree --icons --level=3 --group-directories-first"
        alias la="eza -a --icons --group-directories-first"
    end

    if command -sq bat
        alias cat="bat --theme=base16 --style=numbers,changes"
        alias catp="bat --plain"
    end

    if command -sq lazygit
        alias lg="lazygit"
    end

    alias gs="git status"
    alias gd="git diff"
    alias gl="git log --oneline --graph --decorate -20"
    alias gp="git push"
    alias gc="git commit"

    alias ..="cd .."
    alias ...="cd ../.."
    alias ....="cd ../../.."
    if command -sq zoxide
        alias cd="z"
    end

    alias top="btop 2>/dev/null; or top"
    alias du="du -sh"
    alias df="df -h"
    alias myip="curl -s ifconfig.me"
    if command -sq rg
        alias ports="lsof -i -P -n | rg LISTEN"
        alias grep="rg"
    else
        alias ports="lsof -i -P -n | grep LISTEN"
    end
    if command -sq fd
        alias find="fd"
    end
    if test (uname) = Darwin
        alias flush="sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder"
    end

    alias efish="nvim ~/.config/fish/config.fish"
    alias etmux="nvim ~/.config/tmux/tmux.conf"
    alias envim="nvim ~/.config/nvim/"
    alias ealacritty="nvim ~/.config/alacritty/alacritty.toml"

    alias serve="python3 -m http.server 8080"
    alias enc="openssl enc -aes-256-cbc -salt"
    alias dec="openssl enc -d -aes-256-cbc"
    alias sha="shasum -a 256"
    alias hex="xxd"

    if not set -q TMUX; and not set -q SSH_CONNECTION; and not set -q VSCODE_INJECTION
        if command -sq fastfetch
            fastfetch
        end
    end
end

if test -d /opt/homebrew/bin
    fish_add_path --move /opt/homebrew/bin
end

if test -d /usr/local/bin
    fish_add_path --append /usr/local/bin
end

if test -d /home/linuxbrew/.linuxbrew/bin
    fish_add_path --move /home/linuxbrew/.linuxbrew/bin
end

if test -d $HOME/.linuxbrew/bin
    fish_add_path --move $HOME/.linuxbrew/bin
end

if test -d $HOME/.local/bin
    fish_add_path --append $HOME/.local/bin
end

if test -d "$HOME/.lmstudio/bin"
    fish_add_path --append "$HOME/.lmstudio/bin"
end

if test -d "$HOME/.opencode/bin"
    fish_add_path --append "$HOME/.opencode/bin"
end

if test -f "$HOME/.openclaw/completions/openclaw.fish"
    source "$HOME/.openclaw/completions/openclaw.fish"
end

if test -f "$HOME/.config/fish/local.fish"
    source "$HOME/.config/fish/local.fish"
end
