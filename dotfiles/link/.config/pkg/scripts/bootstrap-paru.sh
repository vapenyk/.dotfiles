#!/usr/bin/bash
set -euo pipefail

if command -v paru >/dev/null; then
    exec sudo pacman -S --needed base-devel
fi

if pacman -Si -- paru >/dev/null 2>&1; then
    exec sudo pacman -S --needed base-devel paru
fi

sudo pacman -S --needed base-devel git

build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT
git clone --depth 1 https://aur.archlinux.org/paru.git "$build_dir"
cd -- "$build_dir"
makepkg -si
