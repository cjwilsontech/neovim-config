#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

sudo pacman -S --needed neovim git make gcc unzip curl ripgrep fd tree-sitter-cli lazygit wl-clipboard

./scripts/check-toolchains.sh
make bootstrap
