import QtQuick
import QtQuick.Layouts

import "../../config/Sizes.js" as Sizes
import qs.config

// Seção da barra: agrupa os módulos de um lado e cuida do alinhamento.
// Se os módulos não couberem no espaço até o relógio, entram no modo compacto.
// Os módulos (BarModule) leem "compact" daqui pelo parent.
RowLayout {
    id: root

    // "left", "center" ou "right"
    property string side: "left"

    readonly property real space: {
        if (root.side === "center")
            return root.parent.width - 2 * Sizes.bar.padding;

        // espaço entre a borda e o começo do relógio
        return Math.max(0, root.parent.width / 2 - BarState.centerWidth / 2
                           - Sizes.bar.padding - 2 * Sizes.module.gap);
    }
    property real fullWidth: 0      // largura com os textos (medida fora do modo compacto)
    readonly property bool compact: fullWidth > space

    onImplicitWidthChanged: {
        if (!compact)
            fullWidth = implicitWidth;
    }

    anchors.left: root.side === "left" ? parent.left : undefined
    anchors.right: root.side === "right" ? parent.right : undefined
    anchors.horizontalCenter: root.side === "center" ? parent.horizontalCenter : undefined
    anchors.leftMargin: Sizes.bar.padding
    anchors.rightMargin: Sizes.bar.padding
    anchors.verticalCenter: parent.verticalCenter
    spacing: Sizes.module.gap

    // a seção central informa a própria largura para as laterais
    Binding {
        target: BarState
        property: "centerWidth"
        value: root.width
        when: root.side === "center"
    }
}
