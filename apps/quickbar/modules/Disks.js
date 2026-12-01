.pragma library

// Leitura do snapshot de modules/disks.sh. A topologia vem do lsblk, os
// contadores do /proc/diskstats e a temperatura do hwmon (ligada pelo caminho
// no sysfs). Nenhum nome de modelo é usado como regra.

const SEP = "\u001f";
const SECTION = "\u001e";

function parse(output) {
    const cut = (output || "").indexOf(SECTION);
    const jsonText = cut >= 0 ? output.slice(0, cut) : output;
    const rest = cut >= 0 ? output.slice(cut + 1) : "";

    let tree = null;
    try {
        tree = JSON.parse(jsonText);
    } catch (error) {
        return [];
    }

    const rows = [];
    const byName = ({});

    for (const d of (tree.blockdevices || [])) {
        if (d.type !== "disk")
            continue;
        if (/^(loop|ram|zram)/.test(d.name))
            continue;
        if (!d.tran && !d.model)
            continue;

        const row = {
            name: d.name,
            model: d.model || d.name,
            size: Number(d.size) || 0,
            tran: d.tran || "",
            rota: d.rota === true,
            mounts: [],
            parts: [],
            temp: null,
            read: 0,
            write: 0,
            readRate: 0,
            writeRate: 0
        };

        walk(d, row);
        byName[d.name] = row;
        rows.push(row);
    }

    for (const line of rest.split("\n")) {
        if (line === "")
            continue;

        const f = line.split(SEP);
        const row = byName[f[1]];
        if (!row)
            continue;

        if (f[0] === "IO" && f.length >= 4) {
            row.read = Number(f[2]) || 0;
            row.write = Number(f[3]) || 0;
        } else if (f[0] === "TEMP" && f.length >= 4) {
            const milli = Number(f[2]);
            if (!(milli > 0))
                continue;
            // se houver mais de um sensor para o mesmo disco, Composite ganha
            if (row.temp === null || (f[3] === "Composite" && row.temp.label !== "Composite"))
                row.temp = { milli: milli, label: f[3] || "" };
        }
    }

    return rows.sort((a, b) => a.name.localeCompare(b.name));
}

// Percorre disco, partições e filhos (LUKS/LVM) juntando as montagens no disco
// e em cada partição. Uma partição criptografada monta no filho, não nela.
function walk(node, target) {
    for (const m of (node.mountpoints || [])) {
        if (m && target.mounts.indexOf(m) === -1)
            target.mounts.push(m);
    }

    for (const child of (node.children || [])) {
        let part = null;
        if (child.type === "part" && target.parts) {
            part = { name: child.name, size: Number(child.size) || 0, mounts: [] };
            target.parts.push(part);
        }

        walk(child, part || target);

        if (part) {
            for (const m of part.mounts) {
                if (target.mounts.indexOf(m) === -1)
                    target.mounts.push(m);
            }
        }
    }
}

const sizeUnits = ["B", "KB", "MB", "GB", "TB", "PB"];

function size(bytes) {
    let v = bytes;
    let i = 0;
    while (v >= 1000 && i < sizeUnits.length - 1) {
        v /= 1000;
        i++;
    }
    return (v >= 10 || i === 0 ? Math.round(v) : v.toFixed(1)) + " " + sizeUnits[i];
}

// taxas em base 1024: B, K, M, G, T
function rate(bytes) {
    const units = ["B", "K", "M", "G", "T"];
    let v = bytes;
    let i = 0;
    while (v >= 1024 && i < units.length - 1) {
        v /= 1024;
        i++;
    }
    return (v >= 10 || i === 0 ? Math.round(v) : v.toFixed(1)) + units[i];
}

const ifaceNames = {
    nvme: "NVMe",
    sata: "SATA",
    usb: "USB",
    mmc: "eMMC",
    virtio: "VirtIO"
};

function iface(tran) {
    return ifaceNames[tran] || (tran ? tran.toUpperCase() : "—");
}

// O transporte USB é o sinal prático de pendrive (um SSD externo também cai
// aqui, mas é o que dá para saber sem abrir o aparelho).
function isFlash(r) {
    return r.tran === "usb";
}

function kind(r) {
    if (isFlash(r))
        return "Pendrive";
    return r.rota ? "HDD" : "SSD";
}

// Ícones da Nerd Font (Material Design): prato do HDD, caixa do drive e
// conector do pendrive.
const icons = {
    hdd: "󰋊",
    ssd: "",
    flash: "󱊞"
};

function icon(r) {
    if (isFlash(r))
        return icons.flash;
    return r.rota ? icons.hdd : icons.ssd;
}
