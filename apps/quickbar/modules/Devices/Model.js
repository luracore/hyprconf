.pragma library

// Leitura do snapshot de modules/devices.sh. Nada aqui depende de modelo: a
// identidade é a porta USB e o nome vem dos descritores.
//
// Cada linha tem uma função quando o udev sabe (mouse, teclado, controle) e
// cai no nome da classe USB quando não sabe.

const SEP = "\u001f";

// Classes USB que este módulo NÃO mostra. Hub (0x09) não é periférico.
// Quando outro módulo assumir uma classe, basta somá-la aqui:
//   0x09 hubs
//   0x08 armazenamento (módulo próprio, com leitura/gravação)
//   0xe0 adaptador Bluetooth (módulo de Bluetooth)
const hiddenClasses = [0x09];

const classNames = {
    0x01: "Áudio",
    0x02: "Comunicação",
    0x03: "Entrada",
    0x05: "Físico",
    0x06: "Imagem",
    0x07: "Impressora",
    0x08: "Armazenamento",
    0x09: "Hub USB",
    0x0a: "CDC",
    0x0b: "Smart card",
    0x0d: "Conteúdo",
    0x0e: "Vídeo",
    0x0f: "Saúde",
    0xdc: "Diagnóstico",
    0xe0: "Wireless",
    0xef: "Diversos",
    0xfe: "Aplicação",
    0xff: "Específico"
};

// Ícones por classe (md-* do Nerd Font), usados quando o udev não diz a função.
// O hub está aqui mesmo estando oculto: basta tirar 0x09 de hiddenClasses.
const classIcons = {
    0x01: "\u{F02CB}", // headphones
    0x06: "\u{F0100}", // camera
    0x07: "\u{F042A}", // printer
    0x08: "\u{F02CA}", // harddisk
    0x09: "\u{F0553}", // usb (hub)
    0x0e: "\u{F05A0}", // webcam
    0xe0: "\u{F05A9}"  // wifi
};

const classIconOrder = [0x01, 0x0e, 0x07, 0x08, 0x09, 0x06, 0xe0];

const kindNames = {
    mouse: "Mouse",
    keyboard: "Teclado",
    gamepad: "Controle",
    touchpad: "Touchpad"
};

const kindIcons = {
    mouse: "\u{F037D}",     // md-mouse
    keyboard: "\u{F030C}",  // md-keyboard
    gamepad: "\u{F0297}",   // md-gamepad_variant
    touchpad: "\u{F07F8}"   // md-trackpad
};

const statusNames = {
    "Charging": "carregando",
    "Discharging": "descarregando",
    "Full": "carregada",
    "Not charging": "na tomada",
    "Unknown": ""
};

function parse(output) {
    const devices = [];
    const hids = ({});
    const batteries = ({});
    const inputs = ({});

    for (const line of (output || "").split("\n")) {
        if (line === "")
            continue;

        const f = line.split(SEP);

        if (f[0] === "USB" && f.length >= 9) {
            devices.push({
                path: f[1],
                vid: f[2],
                pid: f[3],
                cls: parseInt(f[4], 16) || 0,
                ifaces: (f[5] || "").split(",").filter(Boolean).map(p => {
                    const q = p.split("/");
                    return { cls: parseInt(q[0], 16) || 0, proto: parseInt(q[1], 16) || 0 };
                }),
                manufacturer: f[6],
                product: f[7],
                serial: f[8]
            });
        } else if (f[0] === "HID" && f.length >= 5) {
            (hids[f[1]] = hids[f[1]] || []).push({
                vid: parseInt(f[2], 16) || 0,
                pid: parseInt(f[3], 16) || 0,
                name: f[4]
            });
        } else if (f[0] === "BAT" && f.length >= 6) {
            const capacity = Number(f[2]);
            if (!(capacity > 0))
                continue;
            (batteries[f[1]] = batteries[f[1]] || []).push({
                capacity: capacity,
                status: f[3],
                statusText: statusNames[f[3]] !== undefined ? statusNames[f[3]] : f[3].toLowerCase(),
                name: f[4]
            });
        } else if (f[0] === "INP" && f.length >= 4) {
            (inputs[f[1]] = inputs[f[1]] || []).push(parseFlags(f[3]));
        }
    }

    const rows = [];
    for (const d of devices) {
        const all = d.ifaces.length > 0 ? d.ifaces.map(i => i.cls) : [d.cls];
        const unique = all.filter((c, i) => all.indexOf(c) === i);

        if (unique.length === 0 || unique.every(c => hiddenClasses.indexOf(c) !== -1))
            continue;

        const kind = kindOf(inputs[d.path] || []);
        const classLabels = unique.map(c => classNames[c] || ("Classe " + c));

        rows.push({
            key: d.path,
            name: nameOf(d, dedupe(hids[d.path] || [])),
            vid: d.vid,
            pid: d.pid,
            manufacturer: d.manufacturer,
            product: d.product,
            serial: d.serial,
            classes: unique,
            classLabels: classLabels,
            kind: kind,
            label: kind !== null ? kindNames[kind] : classLabels.join(" · "),
            icon: kind !== null ? kindIcons[kind] : iconFor(unique),
            battery: (batteries[d.path] || [])[0] || null
        });
    }

    return rows.sort((a, b) => a.name.localeCompare(b.name));
}

function parseFlags(list) {
    const flags = ({});
    for (const f of (list || "").split(","))
        if (f !== "")
            flags[f.toLowerCase()] = true;
    return flags;
}

// Um mouse com teclas de mídia também se declara teclado; um teclado com roda
// também se declara mouse. O desempate é ter um nó que é só teclado (teclado
// de verdade) e, na dúvida, joystick ganha de ambos.
function kindOf(list) {
    const has = key => list.some(x => x[key] === true);

    if (has("joystick"))
        return "gamepad";
    if (list.some(x => x.keyboard === true && x.mouse !== true
                       && x.joystick !== true && x.touchpad !== true))
        return "keyboard";
    if (has("touchpad"))
        return "touchpad";
    if (has("mouse"))
        return "mouse";
    return null;
}

// O aparelho sem fio aparece como nó HID com PID próprio dentro do receptor
// (G903 LS = 4087, receptor = c539): esse é o nome real. Sem nó pareado, o
// nome do próprio nó HID; sem HID, o descritor do produto.
function nameOf(d, hid) {
    const vid = parseInt(d.vid, 16) || 0;
    const pid = parseInt(d.pid, 16) || 0;

    const paired = hid.filter(h => h.pid !== pid || h.vid !== vid)
                       .map(h => cleanName(h.name))
                       .filter((n, i, a) => a.indexOf(n) === i);
    if (paired.length > 0)
        return paired.join(" · ");

    const names = hid.map(h => cleanName(h.name)).filter((n, i, a) => a.indexOf(n) === i);
    if (names.length > 0)
        return names[0];

    return d.product || d.manufacturer || ("USB " + d.vid + ":" + d.pid);
}

// "8BitDo 8BitDo Arcade Reciever" -> "8BitDo Arcade Reciever"
function cleanName(name) {
    const m = name.match(/^(\S+)\s+\1\s+/);
    return m ? name.slice(m[1].length + 1) : name;
}

function dedupe(list) {
    const out = [];
    for (const x of list) {
        if (!out.some(y => y.name === x.name && y.vid === x.vid && y.pid === x.pid))
            out.push(x);
    }
    return out;
}

function iconFor(classes) {
    for (const c of classIconOrder) {
        if (classes.indexOf(c) !== -1)
            return classIcons[c];
    }
    return "\u{F0553}"; // md-usb
}

const batteryIcons = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];

function batteryIcon(battery) {
    if (battery === null)
        return "";
    if (battery.status === "Charging")
        return "󰂄";
    if (battery.status === "Full")
        return "󰂅";
    return batteryIcons[Math.max(0, Math.min(10, Math.round(battery.capacity / 10)))];
}
