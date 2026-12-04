.pragma library

// Ações da tela de energia, compartilhadas entre o PowerMenu e a visão geral.
// `confirm` pede um segundo clique antes de executar.
const actions = [
    { name: "Bloquear", icon: "󰌾", accent: "primary", confirm: false,
      command: ["sh", "-c", "pidof hyprlock || hyprlock"] },
    { name: "Suspender", icon: "󰤄", accent: "info", confirm: false,
      command: ["systemctl", "suspend"] },
    { name: "Sair", icon: "󰍃", accent: "warning", confirm: true,
      command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
    { name: "Reiniciar", icon: "󰜉", accent: "secondary", confirm: true,
      command: ["systemctl", "reboot"] },
    { name: "Desligar", icon: "󰐥", accent: "error", confirm: true,
      command: ["systemctl", "poweroff"] }
]
