#!/usr/bin/env bash
# Abre o Lura Settings; se já estiver aberto, não abre outro: -n encerra na hora.
set -uo pipefail

exec quickshell -n --path "$HOME/hyprconf/apps/lura-settings"
