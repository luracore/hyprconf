#!/usr/bin/env bash
# Abre o seletor de wallpaper/tema (SUPER + T, HyprSettings e o launcher).
# Se já estiver aberto, não abre outro: -n encerra na hora.
set -uo pipefail

exec quickshell -n --path "$HOME/hyprconf/apps/quickstyle/shell.qml"
