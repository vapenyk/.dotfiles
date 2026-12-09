#!/usr/bin/bash
set -euo pipefail

config="$PKG_CONFIG_DIR/files/ollama.conf"
override=/etc/systemd/system/ollama.service.d/90-cachyos-laptop.conf
reload=false

if ! cmp -s -- "$config" "$override"; then
    sudo install -D -m 0644 -- "$config" "$override"
    reload=true
fi

if [[ "$reload" == true || "$(systemctl show -p NeedDaemonReload --value ollama.service)" == yes ]]; then
    sudo systemctl daemon-reload
    if systemctl is-active --quiet ollama.service; then
        sudo systemctl restart ollama.service
    fi
fi

if ! systemctl is-enabled --quiet ollama.service ||
   ! systemctl is-active --quiet ollama.service; then
    sudo systemctl enable --now ollama.service
fi
