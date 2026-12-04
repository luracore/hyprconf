#!/usr/bin/env bash
# Abre a tela de energia (SUPER + P e o launcher).
# Se já estiver aberta, não abre outra: -n encerra na hora.
set -uo pipefail

exec quickshell -n --path "$HOME/hyprconf/apps/quickpowermenu"
