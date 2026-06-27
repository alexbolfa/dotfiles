export DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/bin"
  /opt/homebrew/bin
  /opt/homebrew/opt/llvm/bin
  /opt/homebrew/opt/openjdk/bin
  $path
)

[[ -f "$HOME/.env" ]] && source "$HOME/.env"

HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=50000
SAVEHIST=50000
setopt append_history
setopt share_history
setopt hist_ignore_dups
setopt hist_reduce_blanks
setopt inc_append_history

autoload -Uz compinit
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump"

export LESS="-SiR"
export PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1

if command -v sccache >/dev/null 2>&1; then
  export RUSTC_WRAPPER="sccache"
  export CC="sccache clang"
  export CXX="sccache clang++"
fi

alias ..="cd .."
alias ...="cd ../.."
alias ll="ls -lah"
alias todo='$EDITOR "$HOME/notes/todo.md"'

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

ZSH_PLUGIN_HOME="${XDG_DATA_HOME}/dotfiles/zsh/plugins"

if [[ -r "$ZSH_PLUGIN_HOME/zsh-vi-mode/zsh-vi-mode.plugin.zsh" ]]; then
  source "$ZSH_PLUGIN_HOME/zsh-vi-mode/zsh-vi-mode.plugin.zsh"
else
  bindkey -v
fi

[[ -r "$ZSH_PLUGIN_HOME/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] \
  && source "$ZSH_PLUGIN_HOME/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -r "$ZSH_PLUGIN_HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] \
  && source "$ZSH_PLUGIN_HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

[[ -f "$HOME/.fzf.zsh" ]] && source "$HOME/.fzf.zsh"
[[ -r "$XDG_CONFIG_HOME/zsh/fzf-history.zsh" ]] && source "$XDG_CONFIG_HOME/zsh/fzf-history.zsh"

if [[ -r "$HOME/.opam/opam-init/init.zsh" ]]; then
  source "$HOME/.opam/opam-init/init.zsh" >/dev/null 2>&1
fi
