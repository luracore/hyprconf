import Quickshell
import QtQuick
import QtQuick.Layouts

import "../../config/Sizes.js" as Sizes
import "../../config/Typo.js" as Typo
import qs.config

// Estilo "block-prefix" do Wayle: [ ícone ][ valor ]
Rectangle {
    id: root

    property string icon: ""
    property int iconSize: Typo.size.large + 2
    property string label: ""
    // texto mais largo esperado; fixa a largura pra não "pular" (ex. "100%")
    property string labelTemplate: ""

    // nome da cor no tema: primary, secondary, tertiary, success, warning, error, info
    property string accent: "primary"
    readonly property color accentColor: Theme.colors[accent] ?? Theme.colors.primary
    readonly property color onAccentColor:
        Theme.colors["on" + accent.charAt(0).toUpperCase() + accent.slice(1)] ?? Theme.colors.background
    property color labelColor: accentColor

    property bool showIcon: icon !== ""
    // compacto: só o ícone (a barra liga quando falta espaço)
    property bool compact: false
    property bool showLabel: label !== "" && !compact
    property bool bordered: false
    property bool active: false
    property bool clickable: true

    // Ação por botão, sem precisar de script: "left", "middle", "right" ->
    //   função        -> chamada direto
    //   lista         -> Quickshell.execDetached(lista)
    //   texto         -> rodado com sh -c
    // Botão sem entrada aqui continua no handler normal (onClicked).
    property var clicks: ({})

    readonly property bool hovered: mouse.containsMouse

    signal clicked(var mouse)
    // +1 por "clique" da roda pra cima, -1 pra baixo (touchpad acumula)
    signal scrolled(int steps)

    function clickAction(button) {
        if (button === Qt.LeftButton)
            return clicks.left;
        if (button === Qt.MiddleButton)
            return clicks.middle;
        if (button === Qt.RightButton)
            return clicks.right;
        return undefined;
    }

    function runClick(action) {
        if (typeof action === "function")
            action();
        else if (Array.isArray(action))
            Quickshell.execDetached(action);
        else if (typeof action === "string" && action !== "")
            Quickshell.execDetached(["sh", "-c", action]);
    }

    property real _wheelAcc: 0

    Layout.alignment: Qt.AlignVCenter
    implicitHeight: Sizes.module.height
    implicitWidth: (showIcon ? iconBlock.width : 0) + (showLabel ? labelBox.width : 0)

    radius: Sizes.module.radius
    color: Theme.colors.surface
    border.width: bordered || active ? 1 : 0
    border.color: accentColor

    Rectangle {
        id: iconBlock
        visible: root.showIcon
        width: root.height
        height: root.height
        radius: root.radius
        color: root.accentColor

        // deixa o lado direito reto, "colando" no valor
        Rectangle {
            visible: root.showLabel
            anchors.right: parent.right
            width: parent.radius
            height: parent.height
            color: parent.color
        }

        Text {
            anchors.centerIn: parent
            text: root.icon
            color: root.onAccentColor
            font.family: Typo.family
            font.pixelSize: root.iconSize
        }
    }

    Item {
        id: labelBox
        visible: root.showLabel
        anchors.left: root.showIcon ? iconBlock.right : parent.left
        width: Math.max(labelText.implicitWidth, metrics.width) + 2 * Sizes.module.labelPadding
        height: root.height

        Text {
            id: labelText
            anchors.centerIn: parent
            text: root.label
            color: root.labelColor
            font.family: Typo.family
            font.pixelSize: Typo.size.normal - 1
            font.weight: Typo.weight.semibold
        }
    }

    TextMetrics {
        id: metrics
        font: labelText.font
        text: root.labelTemplate
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.colors.text
        opacity: root.clickable && root.hovered ? 0.08 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: m => {
            const action = root.clickAction(m.button);
            if (action !== undefined)
                root.runClick(action);
            else
                root.clicked(m);
        }
        onWheel: w => {
            root._wheelAcc += w.angleDelta.y;
            const steps = Math.trunc(root._wheelAcc / 120);
            if (steps !== 0) {
                root._wheelAcc -= steps * 120;
                root.scrolled(steps);
            }
        }
    }
}
