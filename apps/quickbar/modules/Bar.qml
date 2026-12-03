import Quickshell
import QtQuick
import QtQuick.Layouts

import "../config/Sizes.js" as Sizes
import qs.config
import "ui"

import "Cava" as CavaMod
import "Clock" as ClockMod
import "DistroButton" as DistroMod
import "Workspaces" as WorkspacesMod
import "Tray" as TrayMod
import "Network" as NetworkMod
import "Bluetooth" as BluetoothMod
import "Devices" as DevicesMod
import "Disks" as DisksMod
import "Volume" as VolumeMod
import "Brightness" as BrightnessMod
import "System" as SystemMod
import "Notifications" as NotificationsMod

PanelWindow {
    id: barWindow

    // o shell.qml: escolhe em qual monitor a barra fica
    property var shell: null

    // instâncias compartilhadas com a visão geral (aberta pela distro)
    property var modules: ({})

    Component.onCompleted: {
        modules = {
            system: systemModule,
            network: networkModule,
            bluetooth: bluetoothModule,
            disks: disksModule,
            devices: devicesModule,
            brightness: brightnessModule,
            cava: cavaModule
        };
    }

    function setPreferredOutput(name) {
        shell.setPreferredOutput(name);
    }

    anchors.top: true
    anchors.left: true
    anchors.right: true

    implicitHeight: Sizes.bar.height
    color: Theme.colors.background

    Item {
        anchors.fill: parent

        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: Sizes.bar.padding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Sizes.module.gap

            DistroMod.DistroButton {
                id: distroButton
                modules: barWindow.modules
                targetScreen: barWindow.screen
            }
            // o cava antes dos workspaces: não anda quando um workspace abre ou fecha
            CavaMod.Cava { id: cavaModule }
            WorkspacesMod.Workspaces {}
        }

        ClockMod.Clock {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
        }

        RowLayout {
            id: rightRow

            // Os módulos da direita nunca passam por cima do relógio: se não
            // couberem no espaço até ele, ficam compactos (só ícone).
            readonly property real space: parent.width / 2 - clock.width / 2
                                          - Sizes.bar.padding - 2 * Sizes.module.gap
            property real fullWidth: 0      // largura com os textos (medida fora do modo compacto)
            readonly property bool compact: fullWidth > space

            onImplicitWidthChanged: {
                if (!compact)
                    fullWidth = implicitWidth;
            }

            anchors.right: parent.right
            anchors.rightMargin: Sizes.bar.padding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Sizes.module.gap

            TrayMod.Tray {}
            DevicesMod.Devices { id: devicesModule; compact: rightRow.compact }
            DisksMod.Disks { id: disksModule; compact: rightRow.compact }
            NetworkMod.Network { id: networkModule }
            BluetoothMod.Bluetooth { id: bluetoothModule }
            VolumeMod.Volume { id: volumeModule; compact: rightRow.compact }
            BrightnessMod.Brightness { id: brightnessModule; compact: rightRow.compact; bar: barWindow }
            SystemMod.System { id: systemModule; compact: rightRow.compact }

            BarButton {
                compact: rightRow.compact
                icon: notifs.dnd ? "󰂛" : "󰂚"
                label: notifs.count > 0 ? String(notifs.count) : ""
                accent: notifs.hasCritical ? "error"
                      : notifs.dnd ? "info"
                      : notifs.count > 0 ? "warning"
                      : "success"
                active: notifs.centerOpen
                onClicked: notifs.centerOpen = !notifs.centerOpen
            }
        }

        NotificationsMod.Notifications { id: notifs }
    }
}
