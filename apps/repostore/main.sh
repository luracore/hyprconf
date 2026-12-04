#!/usr/bin/env bash
# Abre o RepoStore no terminal padrão (defaults.conf).
# Segura um flock enquanto a janela existir: abrir de novo só avisa.
set -uo pipefail

lock="${XDG_RUNTIME_DIR:-/tmp}/repostore.lock"

exec 9>"$lock"
if ! flock -n 9; then
    notify-send "RepoStore" "já está aberto" 2>/dev/null || true
    exit 0
fi

exec "$HOME/hyprconf/apps/hyprrunner" repostore
