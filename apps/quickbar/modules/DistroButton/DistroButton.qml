import Quickshell.Io
import QtQuick

import "../ui"

BarButton {
    id: root

    // ID do os-release -> ícone Nerd Font
    readonly property var icons: ({
        "arch": "",
        "debian": "",
        "ubuntu": "",
        "fedora": "",
        "nixos": ""
    })

    readonly property string distroId: {
        const match = /^ID="?([^"\n]+)"?$/m.exec(osRelease.text());
        return match ? match[1] : "";
    }

    icon: icons[distroId] ?? ""
    accent: "primary"

    FileView {
        id: osRelease
        path: "/etc/os-release"
        blockLoading: true
    }
}
