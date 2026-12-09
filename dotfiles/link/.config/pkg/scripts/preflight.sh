#!/usr/bin/bash
set -euo pipefail

source /etc/os-release
if [[ "${ID:-}" != cachyos || "$(uname -m)" != x86_64 || "$EUID" == 0 ]]; then
    printf '%s\n' 'Run this profile as your regular user on x86_64 CachyOS.' >&2
    exit 1
fi
