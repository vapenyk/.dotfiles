#!/usr/bin/bash
set -euo pipefail

account=$(id -un)
if [[ "$account" == root ]]; then
    printf '%s\n' 'Run the base sync as your regular user to set the login shell.' >&2
    exit 1
fi

account_entry=$(getent passwd "$account")
if [[ "${account_entry##*:}" != /usr/bin/zsh ]]; then
    sudo usermod --shell /usr/bin/zsh -- "$account"
fi
