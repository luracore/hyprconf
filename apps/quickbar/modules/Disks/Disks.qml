import Quickshell
import Quickshell.Io
import QtQuick
import "../ui"

import "Model.js" as Model

// Discos físicos (hubs virtuais como zram/loop ficam de fora). A barra fica só
// com o ícone, colorido pela maior temperatura; o painel mostra cada disco,
// leitura/escrita, temperatura e partições. A temperatura vem do hwmon e é
// ligada ao disco pelo caminho no sysfs, não pelo modelo.
BarButton {
    id: root

    property var rows: []
    property var previous: ({})
    property real previousTime: 0
    property bool refreshing: false

    readonly property real maxTemp: {
        let t = -1;
        for (const r of root.rows) {
            if (r.temp && r.temp.milli > t)
                t = r.temp.milli;
        }
        return t > 0 ? t / 1000 : -1;
    }

    CommandRunner { id: commands }

    function refresh() {
        if (root.refreshing)
            return;

        root.refreshing = true;
        commands.run(["sh", Quickshell.shellPath("modules/Disks/collect.sh")], (code, out) => {
            root.refreshing = false;
            if (!out)
                return;

            const now = Date.now();
            const dt = root.previousTime > 0 ? (now - root.previousTime) / 1000 : 0;
            const rows = Model.parse(out);
            const next = ({});

            for (const r of rows) {
                const p = root.previous[r.name];
                if (p && dt > 0) {
                    r.readRate = Math.max(0, (r.read - p.r) * 512 / dt);
                    r.writeRate = Math.max(0, (r.write - p.w) * 512 / dt);
                }
                next[r.name] = { r: r.read, w: r.write };
            }

            root.previous = next;
            root.previousTime = now;
            root.rows = rows;
        });
    }

    icon: "󰋊"
    accent: "secondary"
    active: popup.visible

    onClicked: m => {
        if (m.button === Qt.LeftButton)
            root.togglePanel();
    }

    function togglePanel() {
        if (!popup.visible)
            root.refresh();
        popup.visible = !popup.visible;
    }

    // As taxas são a diferença entre duas amostras. Com o painel aberto a
    // amostra é rápida (2 s); fechado, basta uma lenta para a cor da
    // temperatura não envelhecer.
    Timer {
        interval: popup.visible ? 2000 : 15000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: root.refresh()

    BarPopup {
        id: popup

        module: root
        implicitWidth: panel.implicitWidth
        implicitHeight: panel.implicitHeight

        Panel {
            id: panel

            anchors.fill: parent
            disks: root
            active: popup.visible
            onCloseRequested: popup.visible = false
        }
    }

    // qs ipc call disks togglePanel
    IpcHandler {
        target: "disks"
        function togglePanel(): void { root.togglePanel(); }
    }
}
