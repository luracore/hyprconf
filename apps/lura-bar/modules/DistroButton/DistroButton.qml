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

    // esquerdo abre o Lura Power; meio reinicia a barra; direito abre o terminal
    onClicked: m => {
        if (m.button === Qt.LeftButton)
            Quickshell.execDetached([
                Quickshell.env("HOME") + "/hyprconf/apps/lura-power/main.sh"
            ]);
        else if (m.button === Qt.MiddleButton)
            Quickshell.execDetached([
                Quickshell.env("HOME") + "/hyprconf/apps/lura-bar/restart.sh"
            ]);
        else if (m.button === Qt.RightButton)
            Quickshell.execDetached([
                Quickshell.env("HOME") + "/hyprconf/apps/lura-run", "terminal"
            ]);
    }

    FileView {
        id: osRelease
        path: "/etc/os-release"
        blockLoading: true
    }
}
