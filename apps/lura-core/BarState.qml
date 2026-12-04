pragma Singleton

import QtQuick
import Quickshell

// Estado compartilhado entre a barra e os módulos dela.
Singleton {
    id: root

    // largura do relógio, usada pelas seções laterais para não invadi-lo
    property real centerWidth: 0

    // janela da barra (usada por módulos que precisam saber o monitor)
    property var window: null
}
