import Quickshell.Io
import QtQuick
import "../ui"

// Clima via Open-Meteo. A localização é detectada pelo IP na primeira busca;
// para fixar, defina latitude/longitude ou place (ex.: "Curitiba").
BarModule {
    id: root

    property var latitude: null
    property var longitude: null
    property string place: ""

    property string placeLabel: ""
    property var current: null
    property var daily: []
    property string error: ""
    property bool refreshing: false

    CommandRunner { id: commands }

    // Códigos WMO -> descrição e ícone
    function description(code) {
        if (code === 0)
            return "Céu limpo";
        if (code === 1)
            return "Principalmente limpo";
        if (code === 2)
            return "Parcialmente nublado";
        if (code === 3)
            return "Nublado";
        if (code === 45 || code === 48)
            return "Neblina";
        if (code >= 51 && code <= 57)
            return "Garoa";
        if (code >= 61 && code <= 67)
            return "Chuva";
        if (code >= 71 && code <= 77)
            return "Neve";
        if (code >= 80 && code <= 82)
            return "Pancadas de chuva";
        if (code >= 85 && code <= 86)
            return "Pancadas de neve";
        if (code >= 95)
            return "Tempestade";
        return "Tempo instável";
    }

    function iconFor(code, isDay) {
        if (code === 0 || code === 1)
            return isDay ? "󰖙" : "󰖔";
        if (code === 2)
            return isDay ? "󰖕" : "󰖔";
        if (code === 3)
            return "󰖐";
        if (code === 45 || code === 48)
            return "󰖑";
        if (code >= 51 && code <= 67 || code >= 80 && code <= 82)
            return "󰖗";
        if (code >= 71 && code <= 77 || code >= 85 && code <= 86)
            return "󰖘";
        if (code >= 95)
            return "󰖓";
        return "󰖐";
    }

    function accentFor(code) {
        if (code === 0 || code === 1)
            return "yellow";
        if (code === 2)
            return "cyan";
        if (code === 3 || code === 45 || code === 48)
            return "muted";
        if (code >= 95)
            return "magenta";
        if (code >= 71 && code <= 77 || code >= 85 && code <= 86)
            return "cyan";
        return "blue";
    }

    function windDirection(degrees) {
        const dirs = ["N", "NE", "L", "SE", "S", "SO", "O", "NO"];
        return dirs[Math.round(((degrees % 360) / 45)) % 8];
    }

    function dayName(date) {
        const d = new Date(date + "T12:00:00");
        return ["dom", "seg", "ter", "qua", "qui", "sex", "sáb"][d.getDay()];
    }

    function resolveLocation(callback) {
        if (root.latitude !== null && root.longitude !== null) {
            callback(true);
            return;
        }

        if (root.place !== "") {
            const url = "https://geocoding-api.open-meteo.com/v1/search?count=1&language=pt&format=json&name="
                        + encodeURIComponent(root.place);
            commands.run(["curl", "-fsS", "--max-time", "10", url], (code, out) => {
                let result = null;
                if (code === 0) {
                    try {
                        result = (JSON.parse(out).results || [])[0] || null;
                    } catch (error) {
                        result = null;
                    }
                }
                if (result === null) {
                    root.error = "Não encontrei " + root.place;
                    callback(false);
                    return;
                }
                root.latitude = result.latitude;
                root.longitude = result.longitude;
                root.placeLabel = result.name
                    + (result.admin1 ? " · " + result.admin1 : "");
                callback(true);
            });
            return;
        }

        commands.run(["curl", "-fsS", "--max-time", "8", "https://ipinfo.io/json"], (code, out) => {
            let info = null;
            if (code === 0) {
                try {
                    info = JSON.parse(out);
                } catch (error) {
                    info = null;
                }
            }
            const parts = info && typeof info.loc === "string" ? info.loc.split(",") : [];
            const lat = Number(parts[0]);
            const lon = Number(parts[1]);
            if (!isFinite(lat) || !isFinite(lon)) {
                root.error = "Não consegui detectar a localização";
                callback(false);
                return;
            }
            root.latitude = lat;
            root.longitude = lon;
            root.placeLabel = [info.city, info.region].filter(Boolean).join(" · ");
            callback(true);
        });
    }

    function refresh() {
        if (root.refreshing)
            return;

        root.refreshing = true;
        root.resolveLocation(ok => {
            if (!ok) {
                root.refreshing = false;
                return;
            }

            const url = "https://api.open-meteo.com/v1/forecast"
                + "?latitude=" + root.latitude + "&longitude=" + root.longitude
                + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,"
                + "is_day,precipitation,weather_code,wind_speed_10m,wind_direction_10m"
                + "&daily=weather_code,temperature_2m_max,temperature_2m_min,"
                + "precipitation_probability_max,sunrise,sunset"
                + "&timezone=auto&forecast_days=5";

            commands.run(["curl", "-fsS", "--max-time", "12", url], (code, out) => {
                root.refreshing = false;
                if (code !== 0) {
                    root.error = "Sem conexão para buscar o clima";
                    return;
                }

                let data;
                try {
                    data = JSON.parse(out);
                } catch (error) {
                    root.error = "Resposta inválida do clima";
                    return;
                }
                if (!data.current || !data.daily) {
                    root.error = "Dados do clima incompletos";
                    return;
                }

                root.current = data.current;
                root.daily = data.daily.time.map((date, i) => ({
                    date: date,
                    code: data.daily.weather_code[i],
                    max: data.daily.temperature_2m_max[i],
                    min: data.daily.temperature_2m_min[i],
                    rain: data.daily.precipitation_probability_max[i],
                    sunrise: data.daily.sunrise[i],
                    sunset: data.daily.sunset[i]
                }));
                root.error = "";
            });
        });
    }

    function togglePanel() {
        popup.visible = !popup.visible;
    }

    icon: root.current ? root.iconFor(root.current.weather_code, root.current.is_day === 1) : "󰖐"
    label: root.current ? Math.round(root.current.temperature_2m) + "°"
        : root.error ? "—" : ""
    labelTemplate: "00°"
    accent: root.current ? root.accentFor(root.current.weather_code)
        : root.error ? "error" : "muted"
    active: popup.visible

    onClicked: m => {
        if (m.button === Qt.LeftButton)
            root.togglePanel();
    }

    Component.onCompleted: root.refresh()

    Timer {
        // erro (sem rede, localização): tenta de novo em 1 min
        interval: root.error !== "" ? 60 * 1000 : 15 * 60 * 1000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    BarPopup {
        id: popup

        module: root
        implicitWidth: panel.implicitWidth
        implicitHeight: panel.implicitHeight

        Panel {
            id: panel

            anchors.fill: parent
            weather: root
            active: popup.visible
            onCloseRequested: popup.visible = false
        }
    }

    // qs ipc call weather togglePanel|refresh
    IpcHandler {
        target: "weather"

        function togglePanel(): void { root.togglePanel(); }
        function refresh(): void { root.refresh(); }
    }
}
