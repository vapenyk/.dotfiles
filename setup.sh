#!/usr/bin/env bash
set -eu

CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

sudo pacman -Syu --needed git python
./dotfiles/dots apply
export PATH="$HOME/.local/bin:$PATH"
pkg groups
pkg sync --strict-hooks base apps flatpak audio virtualization ollama
