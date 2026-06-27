fzf-history-widget() {
  emulate -L zsh
  setopt pipefail no_aliases

  local selected
  selected=$(
    fc -rl 1 \
      | sed 's/^[[:space:]]*[0-9]*[[:space:]]*//' \
      | awk '!seen[$0]++' \
      | fzf \
        --height=40% \
        --layout=reverse \
        --border=rounded \
        --no-info \
        --tiebreak=index \
        --prompt='history > ' \
        --bind='ctrl-r:toggle-sort' \
        --color='fg:-1,bg:-1,hl:yellow' \
        --color='fg+:-1,bg+:-1,hl+:yellow' \
        --color='prompt:blue,pointer:blue,marker:green,border:blue'
  )

  if [[ -n "$selected" ]]; then
    BUFFER="$selected"
    CURSOR=${#BUFFER}
    zle accept-line
  fi
}

zle -N fzf-history-widget

bind-fzf-history() {
  bindkey '^R' fzf-history-widget
}

bind-fzf-history

zvm_after_init() {
  bind-fzf-history
}
