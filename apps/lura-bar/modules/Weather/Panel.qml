import QtQuick
import QtQuick.Layouts

import "../../config/Typo.js" as Typo
import qs.config
import "../ui"

PanelSurface {
    id: root

    required property var weather

    readonly property var cur: root.weather.current
    readonly property var today: root.weather.daily.length > 0 ? root.weather.daily[0] : null

    readonly property var details: {
        const c = root.cur;
        if (!c)
            return [];

        return [
            { label: "Sensação", value: Math.round(c.apparent_temperature) + "°" },
            { label: "Umidade", value: Math.round(c.relative_humidity_2m) + "%" },
            { label: "Vento", value: Math.round(c.wind_speed_10m) + " km/h "
                + root.weather.windDirection(c.wind_direction_10m) },
            { label: "Chuva", value: root.today ? root.today.rain + "%" : "—" },
            { label: "Nascer", value: root.today ? root.today.sunrise.slice(11, 16) : "—" },
            { label: "Pôr", value: root.today ? root.today.sunset.slice(11, 16) : "—" }
        ];
    }

    implicitWidth: 390

    onActiveChanged: {
        if (active)
            root.weather.refresh();
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        PanelTitle {
            Layout.fillWidth: true
            text: "CLIMA"
        }

        PanelIconButton {
            icon: "󰑓"
            spinning: root.weather.refreshing
            onClicked: root.weather.refresh()
        }
    }

    Text {
        visible: root.cur === null && root.weather.error === ""
        text: "Carregando…"
        color: Theme.colors.muted
        font.family: Typo.family
        font.pixelSize: Typo.size.small
    }

    PanelError {
        visible: root.weather.error !== ""
        text: root.weather.error
    }

    RowLayout {
        Layout.fillWidth: true
        visible: root.cur !== null
        spacing: 14

        Text {
            text: root.cur ? root.weather.iconFor(root.cur.weather_code, root.cur.is_day === 1) : ""
            color: Theme.colors[root.cur ? root.weather.accentFor(root.cur.weather_code) : "muted"]
            font.family: Typo.family
            font.pixelSize: 54
        }

        ColumnLayout {
            spacing: 2

            Text {
                text: root.cur ? Math.round(root.cur.temperature_2m) + "°" : ""
                color: Theme.colors.text
                font.family: Typo.family
                font.pixelSize: 34
                font.weight: Typo.weight.semibold
            }

            Text {
                text: root.cur ? root.weather.description(root.cur.weather_code) : ""
                color: Theme.colors.text
                font.family: Typo.family
                font.pixelSize: Typo.size.normal
            }

            Text {
                visible: root.weather.placeLabel !== ""
                text: root.weather.placeLabel
                color: Theme.colors.muted
                font.family: Typo.family
                font.pixelSize: Typo.size.small
            }
        }

        Item { Layout.fillWidth: true }

        ColumnLayout {
            visible: root.today !== null
            spacing: 2

            Text {
                Layout.alignment: Qt.AlignRight
                text: root.today ? "máx " + Math.round(root.today.max) + "°" : ""
                color: Theme.colors.text
                font.family: Typo.family
                font.pixelSize: Typo.size.small
                font.weight: Typo.weight.semibold
            }

            Text {
                Layout.alignment: Qt.AlignRight
                text: root.today ? "mín " + Math.round(root.today.min) + "°" : ""
                color: Theme.colors.muted
                font.family: Typo.family
                font.pixelSize: Typo.size.small
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        visible: root.cur !== null
        columns: 2
        columnSpacing: 18
        rowSpacing: 8

        Repeater {
            model: root.details

            delegate: RowLayout {
                required property var modelData

                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: modelData.label
                    color: Theme.colors.muted
                    font.family: Typo.family
                    font.pixelSize: Typo.size.small
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: modelData.value
                    color: Theme.colors.text
                    font.family: Typo.family
                    font.pixelSize: Typo.size.small
                    font.weight: Typo.weight.semibold
                }
            }
        }
    }

    PanelDivider { visible: root.weather.daily.length > 0 }

    PanelTitle {
        visible: root.weather.daily.length > 0
        text: "PRÓXIMOS DIAS"
    }

    Repeater {
        model: root.weather.daily

        delegate: RowLayout {
            required property var modelData
            required property int index

            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.preferredWidth: 38
                text: index === 0 ? "Hoje" : root.weather.dayName(modelData.date)
                color: index === 0 ? Theme.colors.text : Theme.colors.muted
                font.family: Typo.family
                font.pixelSize: Typo.size.small
                font.weight: index === 0 ? Typo.weight.semibold : Typo.weight.regular
            }

            Text {
                text: root.weather.iconFor(modelData.code, true)
                color: Theme.colors[root.weather.accentFor(modelData.code)]
                font.family: Typo.family
                font.pixelSize: Typo.size.normal + 2
            }

            Text {
                Layout.preferredWidth: 36
                text: modelData.rain + "%"
                color: Theme.colors.muted
                font.family: Typo.family
                font.pixelSize: Typo.size.small
            }

            Item { Layout.fillWidth: true }

            Text {
                Layout.preferredWidth: 34
                horizontalAlignment: Text.AlignRight
                text: Math.round(modelData.min) + "°"
                color: Theme.colors.muted
                font.family: Typo.family
                font.pixelSize: Typo.size.small
            }

            Text {
                Layout.preferredWidth: 34
                horizontalAlignment: Text.AlignRight
                text: Math.round(modelData.max) + "°"
                color: Theme.colors.text
                font.family: Typo.family
                font.pixelSize: Typo.size.small
                font.weight: Typo.weight.semibold
            }
        }
    }
}
