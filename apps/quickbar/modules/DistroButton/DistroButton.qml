import Quickshell
import Quickshell.Io
import QtQuick
import "../ui"

import "Model.js" as Model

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

    property var sections: []
    property string error: ""
    property bool refreshing: false

    // instâncias dos módulos, para a visão geral reutilizar os painéis
    property var modules: ({})
    // monitor da barra; a visão geral abre no mesmo
    property var targetScreen: null

    icon: icons[distroId] ?? ""
    accent: "primary"

    active: overview.open

    onClicked: m => {
        if (m.button === Qt.LeftButton)
            root.togglePanel();
    }

    function refresh() {
        if (root.refreshing)
            return;

        root.refreshing = true;
        commands.run([
            "fastfetch", "--logo", "none", "--format", "json",
            "--structure",
            "OS:Kernel:Uptime:Packages:WM:CPU:GPU:Memory:Swap:Disk:LocalIp"
        ], (code, out, err) => {
            root.refreshing = false;

            if (code !== 0) {
                root.error = (err || "").trim() || "fastfetch falhou (código " + code + ")";
                return;
            }

            const parsed = Model.parse(out);
            if (parsed === null) {
                root.error = "não consegui ler a saída do fastfetch";
                return;
            }

            root.error = "";
            root.sections = parsed;
        });
    }

    function togglePanel() {
        overview.toggle();
    }

    CommandRunner { id: commands }

    Overview {
        id: overview

        distro: root
        modules: root.modules
    }

    // uptime, memória e swap mudam sem fechar a visão geral
    Timer {
        interval: 10000
        repeat: true
        running: overview.open
        onTriggered: root.refresh()
    }

    // qs ipc call distro togglePanel|refresh
    IpcHandler {
        target: "distro"
        function togglePanel(): void { root.togglePanel(); }
        function refresh(): void { root.refresh(); }
    }

    FileView {
        id: osRelease
        path: "/etc/os-release"
        blockLoading: true
    }
}
