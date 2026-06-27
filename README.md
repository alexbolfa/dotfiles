# dotfiles

Portable macOS/Linux setup for:

- LazyVim/Neovim
- VS Code settings, keybindings, snippets, and extensions
- zsh with vi mode, autosuggestions, syntax highlighting, Starship, and fzf history search
- readline vi mode for bash and other readline shells
- tmux
- Ghostty key passthrough

## Install

```sh
git clone <your-repo-url> ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

The installer backs up replaced files under `~/.dotfiles-backup/<timestamp>/` before creating symlinks.

Useful flags:

```sh
./install.sh --no-packages
./install.sh --no-shell-plugins
./install.sh --no-vscode-extensions
```

## Layout

```text
config/       XDG config directories linked into ~/.config
home/         home-directory dotfiles linked into ~
vscode/       VS Code user settings and extension list
install.sh    macOS/Linux installer
```

## Key Notes

- zsh reverse search is bound to `Ctrl-r` and uses `fzf`.
- zsh vi mode is installed into `~/.local/share/dotfiles/zsh/plugins`.
- VS Code extensions are installed from `vscode/extensions.txt` when the `code` CLI is available.
- The installer supports macOS and Linux only.
