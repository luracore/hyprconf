import QtQuick
import QtQuick.Layouts

import "Model.js" as Model
import "../../config/Sizes.js" as Sizes
import "../../config/Typo.js" as Typo
import qs.config
import "../ui"

PanelSurface {
    id: root

    required property var dev        // o módulo Devices

    property string expanded: ""

    implicitWidth: 400

    function subtitle(r) {
        const parts = [r.label];
        if (r.battery !== null && r.battery.statusText !== "")
            parts.push(r.battery.statusText);
        return parts.filter(Boolean).join("  ·  ");
    }

    function batteryAccent(r) {
        if (r.battery === null)
            return Theme.colors.muted;
        if (r.battery.status === "Charging" || r.battery.status === "Full")
            return Theme.colors.success;
        return r.battery.capacity <= 15 ? Theme.colors.error
             : r.battery.capacity <= 30 ? Theme.colors.warning
             : Theme.colors.success;
    }

    function batteryText(r) {
        if (r.battery === null)
            return "sem bateria";
        return r.battery.capacity + "%"
            + (r.battery.statusText !== "" ? "  ·  " + r.battery.statusText : "");
    }

    spacing: 12

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        PanelTitle {
            Layout.fillWidth: true
            text: "DISPOSITIVOS"
        }

        PanelIconButton {
            icon: "󰑓"
            spinning: root.dev.refreshing
            onClicked: root.dev.refresh()
        }
    }

    Text {
        Layout.fillWidth: true
        visible: root.dev.rows.length === 0
        text: "Nenhum device USB conectado."
        color: Theme.colors.muted
        font.family: Typo.family
        font.pixelSize: Typo.size.small
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Repeater {
            model: root.dev.rows

            delegate: ColumnLayout {
                id: entry

                required property var modelData
                readonly property var r: modelData
                readonly property bool open: root.expanded === r.key

                Layout.fillWidth: true
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 44
                    radius: Sizes.radius.normal
                    color: entry.open || rowMouse.containsMouse ? Theme.hover : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12

                        Text {
                            text: entry.r.icon
                            color: entry.r.battery !== null && entry.r.battery.capacity <= 15
                                ? Theme.colors.error : Theme.colors.text
                            font.family: Typo.family
                            font.pixelSize: Typo.size.large
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            MarqueeText {
                                Layout.fillWidth: true
                                text: entry.r.name
                                hovered: rowMouse.containsMouse
                                weight: entry.r.battery !== null
                                    ? Typo.weight.semibold : Typo.weight.regular
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.subtitle(entry.r)
                                elide: Text.ElideRight
                                color: Theme.colors.muted
                                font.family: Typo.family
                                font.pixelSize: Typo.size.small - 1
                            }
                        }

                        RowLayout {
                            spacing: 4
                            visible: entry.r.battery !== null

                            Text {
                                text: Model.batteryIcon(entry.r.battery)
                                color: root.batteryAccent(entry.r)
                                font.family: Typo.family
                                font.pixelSize: Typo.size.normal
                            }

                            Text {
                                text: entry.r.battery !== null ? entry.r.battery.capacity + "%" : ""
                                color: root.batteryAccent(entry.r)
                                font.family: Typo.family
                                font.pixelSize: Typo.size.normal - 1
                                font.weight: Typo.weight.bold
                                font.features: { "tnum": 1 }
                            }
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.expanded = entry.open ? "" : entry.r.key
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 12
                    Layout.rightMargin: 12
                    Layout.bottomMargin: 8
                    visible: entry.open
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        visible: entry.r.battery !== null
                        implicitHeight: 6
                        radius: 3
                        color: Theme.colors.surface

                        Rectangle {
                            width: parent.width * Math.max(0, Math.min(1, entry.r.battery
                                ? entry.r.battery.capacity / 100 : 0))
                            height: parent.height
                            radius: parent.radius
                            color: root.batteryAccent(entry.r)
                        }
                    }

                    Detail {
                        label: "Bateria"
                        value: root.batteryText(entry.r)
                    }

                    Detail {
                        visible: entry.r.manufacturer !== ""
                        label: "Fabricante"
                        value: entry.r.manufacturer
                    }

                    Detail {
                        visible: entry.r.product !== "" && entry.r.product !== entry.r.name
                        label: "Produto"
                        value: entry.r.product
                    }

                    Detail {
                        label: "Classe USB"
                        value: entry.r.classLabels.join(" · ")
                    }

                    Detail {
                        label: "Identificação"
                        value: entry.r.vid + ":" + entry.r.pid
                    }

                    Detail {
                        label: "Porta"
                        value: entry.r.key
                    }

                    Detail {
                        visible: entry.r.serial !== ""
                        label: "Serial"
                        value: entry.r.serial
                    }
                }
            }
        }
    }

    // Nome capado com reticências; no hover, rola até o fim e volta.
    component MarqueeText: Item {
        id: marquee

        clip: true

        property string text
        property bool hovered: false
        property color color: Theme.colors.text
        property string family: Typo.family
        property int pixelSize: Typo.size.normal - 1
        property int weight: Typo.weight.regular

        readonly property bool overflow: idle.implicitWidth > marquee.width
        readonly property bool scrolling: marquee.hovered && marquee.overflow && marquee.width > 0

        implicitHeight: Math.max(idle.implicitHeight, moving.implicitHeight)

        Text {
            id: idle

            width: marquee.width
            text: marquee.text
            elide: Text.ElideRight
            color: marquee.color
            font.family: marquee.family
            font.pixelSize: marquee.pixelSize
            font.weight: marquee.weight
            visible: !marquee.scrolling
        }

        Text {
            id: moving

            text: marquee.text
            color: marquee.color
            font.family: marquee.family
            font.pixelSize: marquee.pixelSize
            font.weight: marquee.weight
            visible: marquee.scrolling
            x: 0
        }

        SequentialAnimation {
            running: marquee.scrolling
            loops: Animation.Infinite

            PauseAnimation { duration: 700 }

            NumberAnimation {
                target: moving
                property: "x"
                to: Math.min(0, marquee.width - moving.implicitWidth)
                duration: 1600
                easing.type: Easing.InOutQuad
            }

            PauseAnimation { duration: 700 }

            NumberAnimation {
                target: moving
                property: "x"
                to: 0
                duration: 700
                easing.type: Easing.InOutQuad
            }
        }

        onScrollingChanged: {
            if (!marquee.scrolling)
                moving.x = 0;
        }
    }

    component Detail: RowLayout {
        id: detail

        property string label
        property string value

        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: detail.label
            color: Theme.colors.muted
            font.family: Typo.family
            font.pixelSize: Typo.size.small
        }

        Text {
            text: detail.value
            color: Theme.colors.text
            font.family: Typo.family
            font.pixelSize: Typo.size.small
            elide: Text.ElideRight
            Layout.maximumWidth: 240
        }
    }
}
