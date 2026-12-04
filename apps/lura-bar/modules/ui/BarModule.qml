// Base dos módulos da barra: o modo compacto vem da seção onde estão.
BarButton {
    id: root

    readonly property var section: root.parent
    compact: root.section !== null && root.section.compact === true
}
