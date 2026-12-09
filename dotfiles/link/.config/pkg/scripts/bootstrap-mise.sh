#!/usr/bin/bash
set -euo pipefail

if pacman -Si -- mise >/dev/null 2>&1; then
    exec sudo pacman -S --needed mise
fi

installer=$(mktemp)
trap 'rm -f -- "$installer"' EXIT
curl --proto '=https' -fsSL -o "$installer" https://mise.run
MISE_INSTALL_PATH="$HOME/.local/bin/mise" MISE_INSTALL_HELP=0 sh "$installer"
