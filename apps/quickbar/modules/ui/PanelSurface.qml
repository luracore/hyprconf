import QtQuick
import QtQuick.Layouts

import "../../config/Sizes.js" as Sizes
import qs.config

// Com closesOnEscape false, o painel trata o Esc antes (ex.: fechar um
// formulário aberto) em onEscapePressed.
Rectangle {
    id: surface

    property bool active: true
    property bool closesOnEscape: true
    // painéis embutidos (visão geral) desligam o atalho para o Esc não ficar
    // ambíguo entre vários painéis na mesma janela
    property bool handlesEscape: true
    // quando o card tem altura fixa, o conteúdo rola por dentro em vez de
    // vazar para fora do cartão
    property bool scrollable: false
    property int padding: 14
    property alias spacing: column.spacing
    default property alias content: column.data

    signal closeRequested
    signal escapePressed

    implicitHeight: column.implicitHeight + 2 * padding

    color: Theme.colors.background
    radius: Sizes.radius.normal + 2
    border.width: 1
    border.color: Theme.colors.outline

    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        enabled: surface.active && surface.handlesEscape
        onActivated: {
            surface.escapePressed();
            if (surface.closesOnEscape)
                surface.closeRequested();
        }
    }

    Flickable {
        id: scroll

        anchors.fill: parent
        anchors.margins: surface.padding
        contentWidth: width
        // se sobra espaço o conteúdo estica; se falta, o cartão rola
        contentHeight: surface.scrollable ? Math.max(column.implicitHeight, height) : height
        clip: surface.scrollable
        interactive: surface.scrollable && contentHeight > height + 1
        boundsBehavior: Flickable.StopAtBounds

        SmoothScroll {
            view: scroll
            wheelEnabled: surface.scrollable
        }

        ColumnLayout {
            id: column

            width: scroll.width
            height: scroll.contentHeight
            spacing: 14
        }
    }
}
