#!/bin/sh
# Snapshot dos devices USB e das baterias de periférico, só com sysfs.
# Campos separados por \037 (unit separator): nomes com espaço não quebram.
#
#   USB <porta> <vid> <pid> <classe> <"classe/protocolo,..."> <fabricante> <produto> <serial>
#   HID <porta> <vid> <pid> <nome>
#   BAT <porta> <capacidade> <status> <power_supply> <tipo>
#   INP <porta> <evento> <MOUSE,KEYBOARD,JOYSTICK,...>
#
# Não há nenhum nome de modelo aqui: a porta é a identidade e o nome vem dos
# descritores (produto/USB ou HID_NAME). A política de quais classes aparecem
# fica em Devices.js.

for d in /sys/bus/usb/devices/*; do
  [ -r "$d/idVendor" ] || continue

  path=$(basename "$d")
  vid=$(cat "$d/idVendor")
  pid=$(cat "$d/idProduct")
  cls=$(cat "$d/bDeviceClass")

  ifs=""
  for i in "$d"/*:*; do
    [ -r "$i/bInterfaceClass" ] || continue
    ifs="$ifs$(cat "$i/bInterfaceClass")/$(cat "$i/bInterfaceProtocol"),"
  done

  printf 'USB\037%s\037%s\037%s\037%s\037%s\037%s\037%s\037%s\n' \
    "$path" "$vid" "$pid" "$cls" "$ifs" \
    "$(cat "$d/manufacturer" 2>/dev/null)" \
    "$(cat "$d/product" 2>/dev/null)" \
    "$(cat "$d/serial" 2>/dev/null)"

  # nós HID: o filho direto da interface e o dispositivo pareado que a
  # interface expõe (HID++ do receptor, por exemplo, fica um nível abaixo)
  for u in "$d"/*:*/*/uevent "$d"/*:*/*/*/uevent; do
    [ -r "$u" ] || continue
    name=$(sed -n 's/^HID_NAME=//p' "$u")
    [ -n "$name" ] || continue

    id=$(sed -n 's/^HID_ID=//p' "$u")   # barramento:vid:pid
    vid=${id#*:}
    vid=${vid%%:*}
    pid=${id##*:}

    printf 'HID\037%s\037%s\037%s\037%s\n' "$path" "$vid" "$pid" "$name"
  done
done

# Baterias de periférico (scope=Device). Sobe o caminho do power_supply até o
# device USB dono; bateria sem dono USB (Bluetooth) fica com a porta vazia.
for p in /sys/class/power_supply/*; do
  [ -r "$p/scope" ] || continue
  [ "$(cat "$p/scope")" = "Device" ] || continue

  dev=$(readlink -f "$p/device" 2>/dev/null) || continue
  usb=""
  while [ -n "$dev" ] && [ "$dev" != "/" ]; do
    b=$(basename "$dev")
    case "$b" in
      *:*) ;;
      *) [ -d "/sys/bus/usb/devices/$b" ] && { usb="$b"; break; } ;;
    esac
    dev=$(dirname "$dev")
  done

  printf 'BAT\037%s\037%s\037%s\037%s\037%s\n' \
    "$usb" "$(cat "$p/capacity" 2>/dev/null)" \
    "$(cat "$p/status" 2>/dev/null)" "$(basename "$p")" "$(cat "$p/type" 2>/dev/null)"
done

# Função de cada entrada (mouse, teclado, controle), vinda do udev. É isto que
# dá nome e ícone ao aparelho; sem udev o Devices.js cai no nome da classe.
for e in /sys/class/input/event*; do
  [ -r "$e/dev" ] || continue
  data="/run/udev/data/c$(cat "$e/dev")"
  [ -r "$data" ] || continue

  node=$(readlink -f "$e/device" 2>/dev/null) || continue
  usb=""
  while [ -n "$node" ] && [ "$node" != "/" ]; do
    b=$(basename "$node")
    case "$b" in
      *:*) ;;
      *) [ -d "/sys/bus/usb/devices/$b" ] && { usb="$b"; break; } ;;
    esac
    node=$(dirname "$node")
  done
  [ -n "$usb" ] || continue

  flags=""
  for f in MOUSE KEYBOARD JOYSTICK TOUCHPAD TOUCHSCREEN TABLET; do
    grep -q "^E:ID_INPUT_$f=1$" "$data" && flags="$flags$f,"
  done
  [ -n "$flags" ] || continue

  printf 'INP\037%s\037%s\037%s\n' "$usb" "$(basename "$e")" "$flags"
done
