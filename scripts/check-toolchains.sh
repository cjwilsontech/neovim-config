#!/usr/bin/env bash
# Language toolchains are managed outside this config (nvm, go.dev, rustup, ...).
# Mason needs node/python/go to install several servers; rust-analyzer comes from rustup.
set -uo pipefail

missing=0
for tool in node npm python3 go; do
	if ! command -v "$tool" >/dev/null; then
		echo "missing: $tool"
		missing=1
	fi
done

if command -v rustup >/dev/null; then
	rustup component add rust-analyzer
else
	echo "missing: rustup (Rust support disabled until installed)"
fi

if [ "$missing" -ne 0 ]; then
	echo "Install the missing toolchains, then re-run." >&2
	exit 1
fi
