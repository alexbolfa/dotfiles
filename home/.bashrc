export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

[[ -f "$HOME/.fzf.bash" ]] && source "$HOME/.fzf.bash"

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi
