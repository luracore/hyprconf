import QtQuick

// Rolagem de roda para Flickable/ListView, compartilhada pelos apps.
// O Qt move pouco por entalhe (~40 px) e sem animação; aqui andamos mais e
// interpolamos, sem mexer no arrasto/flick normal.
WheelHandler {
    id: root

    property var view: null
    property real step: 170          // pixels por entalhe de 120
    property int duration: 120
    property bool wheelEnabled: true

    property real _targetY: -1

    readonly property bool canScroll: root.view !== null
                                      && root.view.contentHeight > root.view.height + 1

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    target: null
    enabled: root.wheelEnabled && root.canScroll

    onWheel: event => {
        const flick = root.view;
        if (!flick)
            return;

        const maxY = Math.max(0, flick.contentHeight - flick.height);
        if (maxY <= 0) {
            event.accepted = false;
            return;
        }

        // O Hyprland/Qt manda angleDelta E pixelDelta no mesmo evento do mouse.
        // Se usarmos o pixelDelta, um entalhe anda só ~15 px (lento); o
        // angleDelta é o que representa o entalhe de verdade. Já no touchpad
        // os deltas costumam ser fracionados, aí o pixelDelta é melhor.
        const angle = event.angleDelta.y;
        const pixels = event.pixelDelta.y;
        let delta;
        if (pixels !== 0 && angle !== 0 && Math.abs(angle) % 120 !== 0)
            delta = pixels * 1.2;
        else if (angle !== 0)
            delta = angle / 120 * root.step;
        else
            delta = pixels * 1.2;
        if (delta === 0)
            return;

        if (!root.scrollAnim.running || root._targetY < 0)
            root._targetY = flick.contentY;

        // roda para cima (delta positivo) diminui o contentY
        root._targetY = Math.max(0, Math.min(maxY, root._targetY - delta));
        root.scrollAnim.to = root._targetY;
        root.scrollAnim.restart();
        event.accepted = true;
    }

    property NumberAnimation scrollAnim: NumberAnimation {
        target: root.view
        property: "contentY"
        duration: root.duration
        easing.type: Easing.OutCubic
    }

    property Connections viewWatcher: Connections {
        target: root.view

        function onMovementStarted() {
            root._targetY = -1;
            root.scrollAnim.stop();
        }
    }
}
