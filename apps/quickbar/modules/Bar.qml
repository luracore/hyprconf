import Quickshell
import QtQuick

import "../config/Sizes.js" as Sizes
import qs.config
import "ui"

import "Bluetooth" as BluetoothMod
import "Brightness" as BrightnessMod
import "Cava" as CavaMod
import "Clock" as ClockMod
import "Devices" as DevicesMod
import "Disks" as DisksMod
import "DistroButton" as DistroMod
import "Network" as NetworkMod
import "Notifications" as NotificationsMod
import "System" as SystemMod
import "Tray" as TrayMod
import "Volume" as VolumeMod
import "Weather" as WeatherMod
import "Workspaces" as WorkspacesMod

PanelWindow {
    id: barWindow

    // o shell.qml: escolhe em qual monitor a barra fica
    property var shell: null

    function setPreferredOutput(name) {
        shell.setPreferredOutput(name);
    }

    anchors.top: true
    anchors.left: true
    anchors.right: true

    implicitHeight: Sizes.bar.height
    color: Theme.colors.background

    // módulos como o brilho precisam da janela para saber o monitor atual
    Component.onCompleted: BarState.window = barWindow
    Component.onDestruction: {
        if (BarState.window === barWindow)
            BarState.window = null;
    }

    Item {
        anchors.fill: parent

        BarSection {
            side: "left"

            DistroMod.DistroButton {}
            // o cava antes dos workspaces: não anda quando um workspace abre ou fecha
            CavaMod.Cava {}
            WorkspacesMod.Workspaces {}
        }

        BarSection {
            side: "center"

            WeatherMod.Weather {}
            ClockMod.Clock {}
        }

        BarSection {
            side: "right"

            NotificationsMod.Notifications { id: notifs }

            TrayMod.Tray {}
            DevicesMod.Devices {}
            DisksMod.Disks {}
            NetworkMod.Network {}
            BluetoothMod.Bluetooth {}
            VolumeMod.Volume {}
            BrightnessMod.Brightness {}
            SystemMod.System {}
            NotificationsMod.Button { notifs: notifs }
        }
    }
}
