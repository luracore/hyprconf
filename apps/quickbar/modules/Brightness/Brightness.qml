import Quickshell.Io
import QtQuick
import "../ui"

BarButton {
    id: root

    property var bar: null          // a janela da barra (Bar.qml): em qual monitor ela fica
    readonly property var control: displays.primary
    // a visão geral reutiliza o mesmo estado dos monitores do painel da barra
    readonly property var displayState: displays
    readonly property int brightness: control && control.ready ? control.brightness : -1
    readonly property int step: 5
    readonly property int keyStep: 10

    icon: control === null ? "󰍹" : brightness < 34 ? "󰃞" : brightness < 67 ? "󰃟" : "󰃠"
    label: control === null ? "" : brightness < 0 ? "--" : brightness + "%"
    labelTemplate: control === null ? "" : "100%"
    accent: control === null ? "error" : brightness < 50 ? "blue" : "yellow"

    active: popup.visible

    onClicked: m => {
        if (m.button === Qt.LeftButton)
            root.togglePanel();
    }
    onScrolled: steps => {
        if (control)
            control.step(steps * step);
    }

    Displays {
        id: displays

        // o painel foi criado na escala antiga e ficaria borrado: fecha e
        // abre de novo (dá um tempo para o monitor terminar de mudar)
        onGeometryChanged: {
            if (popup.visible) {
                popup.visible = false;
                reopen.restart();
            }
        }
    }

    Timer {
        id: reopen
        interval: 300
        onTriggered: root.togglePanel()
    }

    function togglePanel() {
        popup.visible = !popup.visible;
    }

    BarPopup {
        id: popup

        module: root
        implicitWidth: panel.implicitWidth
        implicitHeight: panel.implicitHeight

        Panel {
            id: panel

            anchors.fill: parent
            displays: displays
            bar: root.bar
            active: popup.visible
            onCloseRequested: popup.visible = false
        }
    }

    // qs ipc call brightness up|down|set 50|togglePanel
    IpcHandler {
        target: "brightness"
        function up(): void { if (root.control) root.control.step(root.keyStep); }
        function down(): void { if (root.control) root.control.step(-root.keyStep); }
        function set(percent: int): void { if (root.control) root.control.set(percent); }
        function togglePanel(): void { root.togglePanel(); }
    }
}
