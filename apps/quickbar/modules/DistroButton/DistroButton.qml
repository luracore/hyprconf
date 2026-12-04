import Quickshell
import Quickshell.Io
import QtQuick

import "../ui"

BarButton {
    id: root

    // ID do os-release -> ícone Nerd Font e cor do tema
    readonly property var distros: ({
        "arch":   { icon: "", color: "blue" },
        "debian": { icon: "", color: "red" },
        "ubuntu": { icon: "", color: "orange" },
        "fedora": { icon: "", color: "blue" },
        "nixos":  { icon: "", color: "cyan" }
    })

    readonly property string distroId: {
        const match = /^ID="?([^"\n]+)"?$/m.exec(osRelease.text());
        return match ? match[1] : "";
    }

    readonly property var distro: root.distros[root.distroId] ?? null

    icon: root.distro ? root.distro.icon : ""
    accent: root.distro ? root.distro.color : "text"

    // botão direito abre o terminal padrão (defaults.conf)
    onClicked: m => {
        if (m.button === Qt.RightButton)
            Quickshell.execDetached([
                Quickshell.env("HOME") + "/hyprconf/apps/hyprrunner", "terminal"
            ]);
    }

    FileView {
        id: osRelease
        path: "/etc/os-release"
        blockLoading: true
    }
}
