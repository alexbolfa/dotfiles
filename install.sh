#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${DOTFILES_BACKUP_DIR:-$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)}"
INSTALL_PACKAGES=1
INSTALL_VSCODE_EXTENSIONS=1
INSTALL_SHELL_PLUGINS=1

if [[ -t 1 ]]; then
  RESET=$'\033[0m'
  BOLD=$'\033[1m'
  DIM=$'\033[2m'
  RED=$'\033[31m'
  GREEN=$'\033[32m'
  YELLOW=$'\033[33m'
  BLUE=$'\033[34m'
  MAGENTA=$'\033[35m'
  CYAN=$'\033[36m'
else
  RESET=""
  BOLD=""
  DIM=""
  RED=""
  GREEN=""
  YELLOW=""
  BLUE=""
  MAGENTA=""
  CYAN=""
fi

usage() {
  cat <<EOF
Usage: ./install.sh [options]

Options:
  --no-packages          Skip package manager installs.
  --no-shell-plugins     Skip zsh/tmux plugin git clones.
  --no-vscode-extensions Skip VS Code extension installs.
  -h, --help             Show this help.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-packages)
      INSTALL_PACKAGES=0
      ;;
    --no-shell-plugins)
      INSTALL_SHELL_PLUGINS=0
      ;;
    --no-vscode-extensions)
      INSTALL_VSCODE_EXTENSIONS=0
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      printf '%sUnknown option:%s %s\n' "$RED" "$RESET" "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

banner() {
  printf '\n%s%s' "$BOLD$CYAN" "dotfiles installer"
  printf '%s\n' "$RESET"
  if [[ -t 1 ]]; then
    for _ in {1..32}; do
      printf '%s=%s' "$MAGENTA" "$RESET"
      sleep 0.01
    done
    printf '\n'
  fi
  printf '%sRepo:%s %s\n' "$DIM" "$RESET" "$DOTFILES_DIR"
  printf '%sBackups:%s %s\n\n' "$DIM" "$RESET" "$BACKUP_DIR"
}

info() {
  printf '%s==>%s %s\n' "$BLUE" "$RESET" "$*"
}

ok() {
  printf '%s[ok]%s %s\n' "$GREEN" "$RESET" "$*"
}

warn() {
  printf '%s[warn]%s %s\n' "$YELLOW" "$RESET" "$*"
}

fail() {
  printf '%s[fail]%s %s\n' "$RED" "$RESET" "$*" >&2
}

spin() {
  local pid="$1"
  local msg="$2"
  local frames='-\|/'
  local i=0

  if [[ ! -t 1 ]]; then
    wait "$pid"
    return $?
  fi

  while kill -0 "$pid" >/dev/null 2>&1; do
    printf '\r%s[%s]%s %s' "$CYAN" "${frames:i++%${#frames}:1}" "$RESET" "$msg"
    sleep 0.08
  done

  wait "$pid"
}

run_step() {
  local msg="$1"
  shift

  local log
  log="$(mktemp "${TMPDIR:-/tmp}/dotfiles-install.XXXXXX")"

  ("$@") >"$log" 2>&1 &
  local pid=$!

  if spin "$pid" "$msg"; then
    printf '\r'
    ok "$msg"
    rm -f "$log"
  else
    local status=$?
    printf '\r'
    fail "$msg"
    tail -n 80 "$log" >&2 || true
    rm -f "$log"
    exit "$status"
  fi
}

has() {
  command -v "$1" >/dev/null 2>&1
}

ensure_sudo() {
  if [[ "${EUID:-$(id -u)}" -ne 0 ]] && has sudo; then
    info "sudo may ask for your password once"
    sudo -v
  fi
}

os_name() {
  uname -s
}

install_homebrew() {
  if has brew; then
    return 0
  fi

  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

install_packages_mac() {
  install_homebrew
  brew update
  brew install git curl zsh neovim starship fzf tmux ripgrep fd
}

install_packages_linux() {
  if has apt-get; then
    ensure_sudo
    sudo apt-get update
    sudo apt-get install -y git curl zsh tmux fzf neovim ripgrep fd-find
  elif has dnf; then
    ensure_sudo
    sudo dnf install -y git curl zsh tmux fzf neovim ripgrep fd-find
  elif has pacman; then
    ensure_sudo
    sudo pacman -Sy --needed --noconfirm git curl zsh tmux fzf neovim ripgrep fd starship
  elif has zypper; then
    ensure_sudo
    sudo zypper install -y git curl zsh tmux fzf neovim ripgrep fd
  else
    warn "No supported package manager found; skipping package installs"
  fi
}

install_starship_if_missing() {
  if has starship; then
    return 0
  fi

  mkdir -p "$HOME/.local/bin"
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
}

install_packages() {
  case "$(os_name)" in
    Darwin)
      install_packages_mac
      ;;
    Linux)
      install_packages_linux
      install_starship_if_missing
      ;;
    *)
      fail "Unsupported OS: $(os_name). This installer supports macOS and Linux."
      exit 1
      ;;
  esac
}

clone_or_update() {
  local repo="$1"
  local dest="$2"

  mkdir -p "$(dirname "$dest")"

  if [[ -d "$dest/.git" ]]; then
    git -C "$dest" pull --ff-only
  elif [[ -e "$dest" ]]; then
    warn "$dest exists and is not a git repo; leaving it alone"
  else
    git clone --depth=1 "$repo" "$dest"
  fi
}

install_shell_plugins() {
  local plugin_home="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/zsh/plugins"

  clone_or_update "https://github.com/jeffreytse/zsh-vi-mode.git" "$plugin_home/zsh-vi-mode"
  clone_or_update "https://github.com/zsh-users/zsh-autosuggestions.git" "$plugin_home/zsh-autosuggestions"
  clone_or_update "https://github.com/zsh-users/zsh-syntax-highlighting.git" "$plugin_home/zsh-syntax-highlighting"
  clone_or_update "https://github.com/tmux-plugins/tpm.git" "$HOME/.tmux/plugins/tpm"
}

backup_path() {
  local target="$1"
  local rel
  rel="${target#$HOME/}"

  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  mv "$target" "$BACKUP_DIR/$rel"
}

link_path() {
  local source="$1"
  local target="$2"

  mkdir -p "$(dirname "$target")"

  if [[ -L "$target" ]]; then
    local current
    current="$(readlink "$target")"
    if [[ "$current" == "$source" ]]; then
      ok "linked ${target#$HOME/}"
      return 0
    fi
    backup_path "$target"
  elif [[ -e "$target" ]]; then
    backup_path "$target"
  fi

  ln -s "$source" "$target"
  ok "linked ${target#$HOME/}"
}

vscode_user_dir() {
  case "$(os_name)" in
    Darwin)
      printf '%s\n' "$HOME/Library/Application Support/Code/User"
      ;;
    Linux)
      printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/Code/User"
      ;;
    *)
      return 1
      ;;
  esac
}

link_dotfiles() {
  export DOTFILES_DIR

  link_path "$DOTFILES_DIR/home/.zshrc" "$HOME/.zshrc"
  link_path "$DOTFILES_DIR/home/.zprofile" "$HOME/.zprofile"
  link_path "$DOTFILES_DIR/home/.bashrc" "$HOME/.bashrc"
  link_path "$DOTFILES_DIR/home/.inputrc" "$HOME/.inputrc"
  link_path "$DOTFILES_DIR/home/.tmux.conf" "$HOME/.tmux.conf"

  link_path "$DOTFILES_DIR/config/nvim" "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
  link_path "$DOTFILES_DIR/config/starship.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml"
  link_path "$DOTFILES_DIR/config/zsh/fzf-history.zsh" "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/fzf-history.zsh"
  link_path "$DOTFILES_DIR/config/ghostty/config" "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config"

  local code_user
  code_user="$(vscode_user_dir)"
  link_path "$DOTFILES_DIR/vscode/settings.json" "$code_user/settings.json"
  link_path "$DOTFILES_DIR/vscode/keybindings.json" "$code_user/keybindings.json"
  link_path "$DOTFILES_DIR/vscode/snippets/global-snippets.code-snippets" \
    "$code_user/snippets/global-snippets.code-snippets"
}

install_vscode_extensions() {
  if ! has code; then
    warn "VS Code CLI 'code' not found; skipping extension installs"
    return 0
  fi

  while IFS= read -r extension; do
    [[ -z "$extension" || "$extension" == \#* ]] && continue
    code --install-extension "$extension" --force
  done <"$DOTFILES_DIR/vscode/extensions.txt"
}

main() {
  banner

  if [[ "$INSTALL_PACKAGES" -eq 1 ]]; then
    run_step "installing packages" install_packages
  else
    warn "Skipping package installs"
  fi

  if [[ "$INSTALL_SHELL_PLUGINS" -eq 1 ]]; then
    run_step "installing shell plugins" install_shell_plugins
  else
    warn "Skipping shell plugin installs"
  fi
  info "linking dotfiles"
  link_dotfiles

  if [[ "$INSTALL_VSCODE_EXTENSIONS" -eq 1 ]]; then
    run_step "installing VS Code extensions" install_vscode_extensions
  else
    warn "Skipping VS Code extension installs"
  fi

  printf '\n%sDone.%s Restart your terminal, then run %snvim%s or %scode%s.\n' \
    "$GREEN$BOLD" "$RESET" "$CYAN" "$RESET" "$CYAN" "$RESET"
}

main "$@"
