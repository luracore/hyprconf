import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

import "../../config/Typo.js" as Typo
import "../../config/PowerActions.js" as PowerActions
import qs.config
import "../ui"

import "../Bluetooth" as BluetoothMod
import "../Brightness" as BrightnessMod
import "../Cava" as CavaMod
import "../Clock" as ClockMod
import "../Disks" as DisksMod
import "../Network" as NetworkMod
import "../Volume" as VolumeMod

// Visão geral: tela cheia da barra com os painéis dos módulos como cards.
// É a "cara" do botão da distro; o fastfetch vira o card de informações.
PanelWindow {
    id: root

    required property var distro        // o módulo DistroButton
    property var modules: ({})

    property bool open: false

    // os módulos são ligados no Bar.qml depois que os ids existem; sem isso os
    // painéis seriam criados com referências vazias
    readonly property bool ready: root.modules.system !== undefined

    readonly property string hostLabel: {
        const user = Quickshell.env("USER") || "";
        const host = Quickshell.env("HOSTNAME") || "";
        if (user !== "" && host !== "")
            return user + "@" + host;
        return host !== "" ? host : user;
    }

    // ação destrutiva aguardando o segundo clique
    property string confirmingPower: ""
    readonly property var powerActions: PowerActions.actions

    function runPowerAction(action) {
        if (action.confirm && root.confirmingPower !== action.name) {
            root.confirmingPower = action.name;
            powerConfirmTimer.restart();
            return;
        }

        root.confirmingPower = "";
        powerConfirmTimer.stop();
        root.close();
        Quickshell.execDetached(action.command);
    }

    function show() {
        open = true;
        root.confirmingPower = "";
        root.distro.refresh();
        content.forceActiveFocus();
    }

    function close() {
        open = false;
        root.confirmingPower = "";
        powerConfirmTimer.stop();
    }

    function toggle() {
        if (open)
            close();
        else
            show();
    }

    function restartBar() {
        close();
        Quickshell.execDetached(["setsid", "-f", Quickshell.shellPath("restart.sh")]);
    }

    function openBarConfig() {
        const path = Quickshell.shellPath("modules/Bar.qml");
        const terminal = Quickshell.env("TERMINAL") || "foot";
        const editor = Quickshell.env("EDITOR") || Quickshell.env("VISUAL") || "nvim";
        close();
        Quickshell.execDetached([terminal, "-e", editor, path]);
    }

    visible: open
    screen: root.distro.targetScreen

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-overview"
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"

    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        enabled: root.open
        onActivated: root.close()
    }

    Timer {
        id: powerConfirmTimer

        interval: 4000
        onTriggered: root.confirmingPower = ""
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.colors.background
        opacity: 0.95
    }

    ColumnLayout {
        id: content

        anchors.fill: parent
        anchors.margins: 32
        spacing: 20
        focus: root.open

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                spacing: 2

                Text {
                    text: "VISÃO GERAL"
                    color: Theme.colors.text
                    font.family: Typo.family
                    font.pixelSize: Typo.size.large + 2
                    font.weight: Typo.weight.semibold
                    font.letterSpacing: 1
                }

                Text {
                    visible: root.hostLabel !== ""
                    text: root.hostLabel
                    color: Theme.colors.muted
                    font.family: Typo.family
                    font.pixelSize: Typo.size.small
                }
            }

            Item { Layout.fillWidth: true }

            Repeater {
                model: root.powerActions

                delegate: PanelButton {
                    required property var modelData

                    readonly property bool armed: root.confirmingPower === modelData.name
                    text: armed ? "Confirmar?" : modelData.icon + "  " + modelData.name
                    accent: armed ? Theme.colors.error
                          : (Theme.colors[modelData.accent] ?? Theme.colors.primary)
                    onClicked: root.runPowerAction(modelData)
                }
            }

            Item { Layout.preferredWidth: 4 }

            PanelButton {
                text: "󰑐  Reiniciar barra"
                onClicked: root.restartBar()
            }

            PanelButton {
                text: "󰒓  Bar.qml"
                onClicked: root.openBarConfig()
            }

            PanelIconButton {
                icon: "󰅖"
                onClicked: root.close()
            }
        }

        Loader {
            id: cardsLoader

            Layout.fillWidth: true
            Layout.fillHeight: true
            active: root.ready
            sourceComponent: cardsComponent
        }
    }

    Component {
        id: cardsComponent

        ColumnLayout {
            id: grid

            width: cardsLoader.width
            height: cardsLoader.height
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: (grid.height - grid.spacing) / 2
                spacing: 18

                Panel {
                    distro: root.distro
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }

                BrightnessMod.Panel {
                    displays: root.modules.brightness.displayState
                    bar: root.modules.brightness.bar
                    autoExpandFirst: true
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }

                NetworkMod.Panel {
                    net: root.modules.network
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }

                ClockMod.Calendar {
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: (grid.height - grid.spacing) / 2
                spacing: 18

                DisksMod.Panel {
                    disks: root.modules.disks
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }

                VolumeMod.Panel {
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }

                BluetoothMod.Panel {
                    bt: root.modules.bluetooth
                    autoExpandConnected: true
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }

                CavaMod.Panel {
                    cava: root.modules.cava
                    detailed: true
                    active: root.open
                    handlesEscape: false
                    scrollable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 0
                    onCloseRequested: root.close()
                }
            }
        }
    }
}
