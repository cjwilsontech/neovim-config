#!/usr/bin/env bash
set -euo pipefail

# LSP servers and formatters are installed by Mason on first launch.
brew install neovim ripgrep fd tree-sitter-cli

pip3 install --user --upgrade pynvim
npm install -g neovim
