#!/usr/bin/bash
set -euo pipefail

if ! systemctl is-enabled --quiet docker.service ||
   ! systemctl is-active --quiet docker.service; then
    sudo systemctl enable --now docker.service
fi

if [[ "${DOCKER_ADD_USER_TO_GROUP:-0}" == 1 ]]; then
    account=$(id -un)
    groups=$(id -nG -- "$account")
    if ! grep -qw -- docker <<< "$groups"; then
        sudo usermod --append --groups docker -- "$account"
    fi
fi
