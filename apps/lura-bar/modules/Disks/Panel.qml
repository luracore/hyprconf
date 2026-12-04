import QtQuick
import QtQuick.Layouts

import "Model.js" as Model
import "../../config/Sizes.js" as Sizes
import "../../config/Typo.js" as Typo
import qs.config
import "../ui"

PanelSurface {
    id: root

    required property var disks        // o módulo Disks

    property string expanded: ""

    implicitWidth: 420

    function tempText(r) {
        return r.temp ? Math.round(r.temp.milli / 1000) + "°C" : "—";
    }

    function tempColor(r) {
        if (!r.temp)
            return Theme.colors.muted;
        const c = r.temp.milli / 1000;
        return c >= 70 ? Theme.colors.red
             : c >= 55 ? Theme.colors.yellow
             : Theme.colors.blue;
    }

    function subtitle(r) {
        const head = Model.isFlash(r)
            ? Model.kind(r)
            : Model.iface(r.tran) + " · " + Model.kind(r);
        return head + " · " + Model.size(r.size);
    }

    function rates(r) {
        return "R " + Model.rate(r.readRate) + "/s   W " + Model.rate(r.writeRate) + "/s";
    }

    spacing: 12

    onActiveChanged: {
        if (active)
            root.disks.refresh();
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        PanelTitle {
            Layout.fillWidth: true
            text: "DISCOS"
        }

        PanelIconButton {
            icon: "󰑓"
            spinning: root.disks.refreshing
            onClicked: root.disks.refresh()
        }
    }

    Text {
        Layout.fillWidth: true
        visible: root.disks.rows.length === 0
        text: "Nenhum disco encontrado."
        color: Theme.colors.muted
        font.family: Typo.family
        font.pixelSize: Typo.size.small
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Repeater {
            model: root.disks.rows

            delegate: ColumnLayout {
                id: entry

                required property var modelData
                readonly property var r: modelData
                readonly property bool open: root.expanded === r.name

                Layout.fillWidth: true
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 66
                    radius: Sizes.radius.normal
                    color: entry.open || rowMouse.containsMouse ? Theme.hover : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12

                        Text {
                            text: Model.icon(entry.r)
                            color: entry.r.temp && entry.r.temp.milli / 1000 >= 70
                                ? Theme.colors.error : Theme.colors.text
                            font.family: Typo.family
                            font.pixelSize: Typo.size.large
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: entry.r.model
                                elide: Text.ElideRight
                                color: Theme.colors.text
                                font.family: Typo.family
                                font.pixelSize: Typo.size.normal - 1
                                font.weight: Typo.weight.semibold
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.subtitle(entry.r)
                                elide: Text.ElideRight
                                color: Theme.colors.muted
                                font.family: Typo.family
                                font.pixelSize: Typo.size.small - 1
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.rates(entry.r)
                                elide: Text.ElideRight
                                color: Theme.colors.text
                                font.family: Typo.family
                                font.pixelSize: Typo.size.small - 1
                                font.features: { "tnum": 1 }
                            }
                        }

                        RowLayout {
                            spacing: 4

                            Text {
                                text: "󰔏"
                                color: root.tempColor(entry.r)
                                font.family: Typo.family
                                font.pixelSize: Typo.size.normal
                            }

                            Text {
                                text: root.tempText(entry.r)
                                color: root.tempColor(entry.r)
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
                        onClicked: root.expanded = entry.open ? "" : entry.r.name
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 12
                    Layout.rightMargin: 12
                    Layout.bottomMargin: 8
                    visible: entry.open
                    spacing: 6

                    Detail {
                        label: "Leitura"
                        value: Model.rate(entry.r.readRate) + "/s"
                    }

                    Detail {
                        label: "Escrita"
                        value: Model.rate(entry.r.writeRate) + "/s"
                    }

                    Detail {
                        label: "Temperatura"
                        value: entry.r.temp
                            ? root.tempText(entry.r)
                              + (entry.r.temp.label !== "" ? "  ·  " + entry.r.temp.label : "")
                            : "sem sensor"
                    }

                    Detail {
                        label: "Interface"
                        value: Model.iface(entry.r.tran)
                    }

                    Detail {
                        label: "Tipo"
                        value: Model.kind(entry.r)
                    }

                    Detail {
                        label: "Tamanho"
                        value: Model.size(entry.r.size)
                    }

                    Detail {
                        label: "Montagens"
                        value: entry.r.mounts.length > 0
                            ? entry.r.mounts.join("  ·  ")
                            : "sem montagem"
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: 2
                        visible: entry.r.parts.length > 0
                        text: "PARTIÇÕES"
                        color: Theme.colors.muted
                        font.family: Typo.family
                        font.pixelSize: Typo.size.small - 1
                        font.weight: Typo.weight.semibold
                    }

                    Repeater {
                        model: entry.r.parts

                        delegate: RowLayout {
                            required property var modelData
                            readonly property var p: modelData

                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: p.name
                                color: Theme.colors.text
                                font.family: Typo.family
                                font.pixelSize: Typo.size.small
                            }

                            Text {
                                Layout.fillWidth: true
                                text: p.mounts.length > 0
                                    ? p.mounts.join("  ·  ")
                                    : "sem montagem"
                                elide: Text.ElideRight
                                color: Theme.colors.muted
                                font.family: Typo.family
                                font.pixelSize: Typo.size.small
                            }

                            Text {
                                text: Model.size(p.size)
                                color: Theme.colors.muted
                                font.family: Typo.family
                                font.pixelSize: Typo.size.small
                                font.features: { "tnum": 1 }
                            }
                        }
                    }
                }
            }
        }
    }

    PanelDivider {}

    Text {
        Layout.fillWidth: true
        text: "Leitura/escrita a cada 2 s com o painel aberto. Temperatura pelo hwmon; SATA precisa do módulo drivetemp."
        wrapMode: Text.WordWrap
        color: Theme.colors.muted
        font.family: Typo.family
        font.pixelSize: Typo.size.small - 1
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
            Layout.maximumWidth: 260
        }
    }
}
