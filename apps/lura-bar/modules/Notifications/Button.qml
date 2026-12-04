import "../ui"

// Botão da barra que abre a central de notificações.
BarModule {
    id: root

    required property var notifs

    icon: root.notifs.dnd ? "󰂛" : "󰂚"
    label: root.notifs.count > 0 ? String(root.notifs.count) : ""
    accent: root.notifs.hasCritical ? "error"
          : root.notifs.dnd ? "info"
          : root.notifs.count > 0 ? "warning"
          : "success"
    active: root.notifs.centerOpen
    onClicked: root.notifs.centerOpen = !root.notifs.centerOpen
}
