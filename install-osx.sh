#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

brew install neovim make ripgrep fd tree-sitter-cli lazygit

./scripts/check-toolchains.sh
make bootstrap
