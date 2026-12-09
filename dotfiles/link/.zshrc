typeset -U path
path=("$HOME/.local/bin" $path)
export EDITOR=micro
if [[ -n ${XDG_RUNTIME_DIR:-} ]]; then
  export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/rbw/ssh-agent-socket"
fi

[[ -o interactive ]] || return

if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# History shared by interactive terminals.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS

# Navigation and completion.
setopt AUTO_CD CORRECT
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|?=**'

# Readline-style editing and prefix history search.
bindkey -e
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^[OA' history-beginning-search-backward
bindkey '^[OB' history-beginning-search-forward

alias ls='ls --color=auto'
alias ll='ls -lh'
alias la='ls -lAh'
alias lt='ls -lRh'
alias l='ls -CF'

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}

# Initialize completion before loading fzf's shell integration.
autoload -Uz compinit
compinit
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi
