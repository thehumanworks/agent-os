# Interactive bash setup, sourced from ~/.bashrc (managed by mise dotfiles).
# Ported from home-manager modules/bash.nix, utilities.nix and git.nix.

[[ $- == *i* ]] || return

# Tools below come from mise. Bootstrap writes mise's own activation block into
# ~/.bashrc after this one, so activate here if it hasn't happened yet (repeats are no-ops).
if [[ -z ${MISE_SHELL:-} ]]; then
  _mise_bin=$(command -v mise || echo "$HOME/.local/bin/mise")
  [[ -x $_mise_bin ]] && eval "$("$_mise_bin" activate bash)"
  unset _mise_bin
fi

# History
HISTCONTROL=ignoreboth:erasedups
HISTFILESIZE=200000
HISTSIZE=50000
HISTIGNORE=ls:ll:la:lt:lla:cd:pwd:exit:clear:fg:bg

shopt -s histappend checkwinsize extglob globstar checkjobs cdspell dirspell

# Completion (apt:bash-completion / brew:bash-completion@2)
if [[ ! -v BASH_COMPLETION_VERSINFO ]]; then
  for _bc in /usr/share/bash-completion/bash_completion /opt/homebrew/etc/profile.d/bash_completion.sh; do
    [[ -r $_bc ]] && { . "$_bc"; break; }
  done
  unset _bc
fi

# Aliases
alias gs='git status -sb'
alias gc='git commit -m'
alias gp='git push'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias vimdiff='nvim -d'
if command -v eza >/dev/null; then
  alias eza='eza --icons never --git --group-directories-first'
  alias ls=eza
  alias ll='eza -l'
  alias la='eza -a'
  alias lt='eza --tree'
  alias lla='eza -la'
fi

# fzf
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border=rounded --info=inline-right'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {} 2>/dev/null'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=never {} 2>/dev/null'"
command -v fzf >/dev/null && eval "$(fzf --bash)"

command -v zoxide >/dev/null && eval "$(zoxide init bash)"

# lazygit that cds into the repo you switched to inside it
lg() {
  export LAZYGIT_NEW_DIR_FILE=~/.lazygit/newdir
  command lazygit "$@"
  if [[ -f $LAZYGIT_NEW_DIR_FILE ]]; then
    cd "$(cat "$LAZYGIT_NEW_DIR_FILE")" || return
    rm -f "$LAZYGIT_NEW_DIR_FILE"
  fi
}

# Prompt and ble.sh only for humans: skip non-TTY, dumb, CI and AI-agent shells.
if [[ -t 0 && -t 1 && ${TERM:-dumb} != dumb && -z ${BLE_DISABLE:-} && -z ${CI:-} && -z ${PI_CODING_AGENT:-}${CODEX_SANDBOX:-}${CLAUDECODE:-} ]]; then
  PS1='\[\e[1m\]▲\[\e[0m\] \[\e[94m\]\w\[\e[0m\]\n\[\e[35m\]❯\[\e[0m\] '

  # ble.sh is optional (not packaged by mise); install it to ~/.local/share/blesh to use it.
  _blesh=~/.local/share/blesh/ble.sh
  if [[ -v BLE_VERSION ]] || { [[ -r $_blesh ]] && source "$_blesh" --attach=prompt; }; then
    ble/base/is-wsl && bleopt complete_auto_delay=250
    ble-import -d integration/fzf-completion
    ble-import -d integration/fzf-key-bindings
    ble-import -d integration/zoxide
    ble-bind -f up 'history-search-backward immediate-accept:point=end:hide-status'
    ble-bind -f down 'history-search-forward immediate-accept:point=end:hide-status'
  fi
  unset _blesh
fi
