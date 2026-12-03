#!/bin/sh
# Reinicia a barra inteira: mata a instância e sobe de novo, para garantir
# que o QML, os processos e o estado foram recriados do zero.
# Chamado pela visão geral; roda destacado para sobreviver ao kill.

set -u

path="$HOME/hyprconf/apps/quickbar"
log="${TMPDIR:-/tmp}/quickbar.log"

quickshell kill --path "$path" >/dev/null 2>&1 || true

# pequena espera para a instância antiga soltar a camada e o IPC
sleep 0.4

exec setsid -f quickshell --path "$path" >"$log" 2>&1 </dev/null
