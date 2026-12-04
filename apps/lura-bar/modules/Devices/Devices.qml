import Quickshell
import Quickshell.Io
import QtQuick
import "../ui"

import "Model.js" as Model

// Devices USB (hubs de fora). Nome e bateria vêm só do sysfs: nada aqui
// conhece modelo de mouse ou teclado, então trocar o periférico não muda o
// código. A política de classes fica em Model.js (hiddenClasses).
BarModule {
    id: root

    property var rows: []
    property bool refreshing: false

    CommandRunner { id: commands }

    function refresh() {
        if (root.refreshing)
            return;

        root.refreshing = true;
        commands.run(["sh", Quickshell.shellPath("modules/Devices/collect.sh")], (code, out) => {
            root.refreshing = false;
            if (code === 0)
                root.rows = Model.parse(out);
        });
    }

    icon: "󰕓"
    label: ""
    accent: "primary"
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

    Component.onCompleted: root.refresh()

    BarPopup {
        id: popup

        module: root
        implicitWidth: panel.implicitWidth
        implicitHeight: panel.implicitHeight

        Panel {
            id: panel

            anchors.fill: parent
            dev: root
            active: popup.visible
            onCloseRequested: popup.visible = false
        }
    }

    // qs ipc call devices togglePanel
    IpcHandler {
        target: "devices"
        function togglePanel(): void { root.togglePanel(); }
    }
}
