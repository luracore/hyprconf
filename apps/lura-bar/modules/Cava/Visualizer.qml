import QtQuick

// Barras grandes do cava, usadas na visão geral (o botão da barra desenha
// uma versão menor). Os valores vêm do módulo Cava, em 0-100.
Item {
    id: root

    property var values: []
    property color barColor: "white"
    property int gap: 2
    property int minimumHeight: 2

    implicitHeight: 64

    Row {
        id: row

        anchors.fill: parent
        spacing: root.gap

        Repeater {
            model: root.values.length

            Rectangle {
                required property int index

                readonly property real value:
                    Math.min(100, Math.max(0, Number(root.values[index]) || 0))
                readonly property int count: Math.max(1, root.values.length)

                width: Math.max(1, (row.width - row.spacing * (count - 1)) / count)
                height: Math.max(root.minimumHeight, row.height * value / 100)
                y: row.height - height
                radius: 1
                color: root.barColor
            }
        }
    }
}
