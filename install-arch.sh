#!/usr/bin/env bash
set -euo pipefail

# LSP servers and formatters are installed by Mason on first launch.
sudo pacman -S --needed neovim clang make ripgrep fd tree-sitter-cli python python-pip python-pynvim wl-clipboard nvm

echo 'export NVM_DIR=~/.nvm' >>~/.zshrc
echo '[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"' >>~/.zshrc
export NVM_DIR=~/.nvm
# shellcheck disable=SC1091
. /usr/share/nvm/init-nvm.sh
nvm install stable

npm install -g neovim
