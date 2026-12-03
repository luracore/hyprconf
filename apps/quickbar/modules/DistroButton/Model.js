.pragma library

// Tradução da saída JSON do fastfetch para as fileiras do painel. O fastfetch
// devolve uma lista de módulos; aqui cada tipo vira um valor curto. O painel
// não conhece o formato do fastfetch, só as seções prontas.

const SECTIONS = [
    { title: "SISTEMA", types: ["OS", "Kernel", "Uptime", "Packages", "WM"] },
    { title: "HARDWARE", types: ["CPU", "GPU", "Memory", "Swap", "Disk"] },
    { title: "REDE", types: ["LocalIp"] }
];

const META = {
    "OS": { icon: "", label: "Sistema" },
    "Kernel": { icon: "󰌽", label: "Kernel" },
    "Uptime": { icon: "󰅐", label: "Ligado há" },
    "Packages": { icon: "󰏗", label: "Pacotes" },
    "WM": { icon: "󰖲", label: "WM" },
    "CPU": { icon: "󰻠", label: "CPU" },
    "GPU": { icon: "󰢮", label: "GPU" },
    "Memory": { icon: "󰍛", label: "Memória" },
    "Swap": { icon: "󰓅", label: "Swap" },
    "Disk": { icon: "󰋊", label: "Disco" },
    "LocalIp": { icon: "󰩠", label: "IP local" }
};

function toBytes(n) {
    if (n === null || n === undefined)
        return "—";

    const units = ["B", "KiB", "MiB", "GiB", "TiB"];
    let value = Number(n);
    let unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
        value /= 1024;
        unit += 1;
    }

    const digits = unit === 0 ? 0 : value >= 100 ? 0 : value >= 10 ? 1 : 2;
    return value.toFixed(digits).replace(".", ",") + " " + units[unit];
}

function toDuration(seconds) {
    const total = Math.max(0, Number(seconds) || 0);
    const days = Math.floor(total / 86400);
    const hours = Math.floor((total % 86400) / 3600);
    const minutes = Math.floor((total % 3600) / 60);

    if (days > 0)
        return days + "d " + hours + "h";
    if (hours > 0)
        return hours + "h " + minutes + "m";
    return minutes + "m";
}

// arrays do fastfetch ora vêm como lista, ora como objeto com chaves "0", "1"...
function items(result) {
    if (!result)
        return [];
    if (Array.isArray(result))
        return result;
    if (typeof result !== "object")
        return [];

    return Object.keys(result)
        .filter(key => /^\d+$/.test(key))
        .sort((a, b) => Number(a) - Number(b))
        .map(key => result[key]);
}

function format(type, result) {
    switch (type) {
    case "OS":
        return result.prettyName || result.name || "";
    case "Kernel":
        return [result.name, result.release].filter(Boolean).join(" ");
    case "Uptime":
        return toDuration(result.uptime / 1000);   // o JSON do fastfetch usa ms
    case "Packages": {
        const parts = [];
        if (result.pacman > 0)
            parts.push(result.pacman + " pacman");
        if (result.flatpakUser > 0)
            parts.push(result.flatpakUser + " flatpak");
        return parts.length > 0 ? parts.join(" · ") : (result.all || 0) + " pacotes";
    }
    case "WM":
        return [result.prettyName || result.processName, result.version].filter(Boolean).join(" ");
    case "CPU": {
        const threads = result.cores && result.cores.logical
            ? " · " + result.cores.logical + " threads" : "";
        return (result.cpu || "") + threads;
    }
    case "GPU":
        return items(result).map(gpu => gpu.name).filter(Boolean).join(" · ");
    case "Memory": {
        const percent = result.total ? Math.round(result.used / result.total * 100) : 0;
        return toBytes(result.used) + " / " + toBytes(result.total) + " (" + percent + "%)";
    }
    case "Swap": {
        let used = 0;
        let total = 0;
        for (const swap of items(result)) {
            used += Number(swap.used) || 0;
            total += Number(swap.total) || 0;
        }
        if (total === 0)
            return "";
        return toBytes(used) + " / " + toBytes(total)
            + " (" + Math.round(used / total * 100) + "%)";
    }
    case "Disk": {
        const list = items(result);
        if (list.length === 0)
            return "";
        return list.map(disk => disk.mountpoint + " " + toBytes(disk.bytes.free)).join(" · ") + " livres";
    }
    case "LocalIp":
        return items(result)
            .map(net => (net.ipv4 || "—") + (net.name ? " (" + net.name + ")" : ""))
            .join(" · ");
    }
    return "";
}

// Devolve [{ title, rows: [{ icon, label, value }] }], ou null se a saída não
// for JSON válido.
function parse(output) {
    let data = null;
    try {
        data = JSON.parse(output);
    } catch (error) {
        return null;
    }

    if (!Array.isArray(data))
        return null;

    const results = ({});
    for (const entry of data) {
        if (entry && entry.type && entry.result !== undefined)
            results[entry.type] = entry.result;
    }

    const sections = [];
    for (const section of SECTIONS) {
        const rows = [];
        for (const type of section.types) {
            if (results[type] === undefined)
                continue;

            const value = format(type, results[type]);
            if (!value)
                continue;

            const meta = META[type];
            rows.push({ icon: meta.icon, label: meta.label, value: value });
        }

        if (rows.length > 0)
            sections.push({ title: section.title, rows: rows });
    }

    return sections;
}
