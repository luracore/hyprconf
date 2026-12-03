import QtQuick
import QtQuick.Layouts

import "../../config/Typo.js" as Typo
import qs.config
import "../ui"

PanelSurface {
    id: root

    required property var distro        // o módulo DistroButton

    implicitWidth: 470

    onActiveChanged: {
        if (active)
            root.distro.refresh();
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        PanelTitle {
            Layout.fillWidth: true
            text: "INFORMAÇÕES"
        }

        PanelIconButton {
            icon: "󰑓"
            spinning: root.distro.refreshing
            onClicked: root.distro.refresh()
        }
    }

    Text {
        Layout.fillWidth: true
        visible: root.distro.refreshing && root.distro.sections.length === 0
        text: "Lendo informações…"
        color: Theme.colors.muted
        font.family: Typo.family
        font.pixelSize: Typo.size.small
    }

    PanelError {
        text: root.distro.error
        visible: root.distro.error !== ""
    }

    Repeater {
        model: root.distro.sections

        delegate: ColumnLayout {
            id: section

            required property var modelData
            required property int index

            Layout.fillWidth: true
            spacing: 7

            PanelDivider { visible: section.index > 0 }

            Text {
                Layout.fillWidth: true
                text: section.modelData.title
                color: Theme.colors.muted
                font.family: Typo.family
                font.pixelSize: Typo.size.small - 1
                font.weight: Typo.weight.semibold
                font.letterSpacing: 1
            }

            Repeater {
                model: section.modelData.rows

                delegate: RowLayout {
                    required property var modelData

                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: modelData.icon
                        color: Theme.colors.muted
                        font.family: Typo.family
                        font.pixelSize: Typo.size.normal
                    }

                    Text {
                        Layout.preferredWidth: 74
                        text: modelData.label
                        color: Theme.colors.muted
                        font.family: Typo.family
                        font.pixelSize: Typo.size.small + 1
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.value
                        color: Theme.colors.text
                        font.family: Typo.family
                        font.pixelSize: Typo.size.small + 1
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
