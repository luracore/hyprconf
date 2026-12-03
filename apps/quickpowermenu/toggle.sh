#!/usr/bin/env bash
# Abre a tela de energia, ou fecha se já estiver aberta
# (SUPER + P e o botão da distro).
set -uo pipefail

path="$HOME/hyprconf/apps/quickpowermenu"

# a tela só existe enquanto está na tela: se o IPC responde, ela fecha
if quickshell ipc --path "$path" call power toggle >/dev/null 2>&1; then
  exit 0
fi

# -n: não abre um segundo se o atalho for apertado durante a abertura
exec quickshell -n --path "$path"
