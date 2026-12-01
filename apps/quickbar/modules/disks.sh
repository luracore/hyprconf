#!/bin/sh
# Snapshot dos discos físicos. A primeira seção é o JSON do lsblk; depois do
# separador \036 vêm linhas com campos separados por \037:
#
#   IO   <disco> <setores_lidos> <setores_escritos>
#   TEMP <disco> <miligraus> <rótulo>
#
# Nada aqui depende de modelo: o disco é o nome do bloco e a temperatura é
# ligada pelo caminho do hwmon no sysfs (nvme, drivetemp, ...).

lsblk -J -b -o NAME,TYPE,SIZE,MODEL,MOUNTPOINTS,ROTA,TRAN,PKNAME
printf '\036\n'

# setores de 512 bytes, iguais para todos os discos
awk '{ printf "IO\037%s\037%s\037%s\n", $3, $6, $10 }' /proc/diskstats

for h in /sys/class/hwmon/hwmon*; do
  [ -d "$h" ] || continue
  dev=$(readlink -f "$h/device" 2>/dev/null) || continue

  # prefere o sensor "Composite" (NVMe); senão o primeiro temp*_input
  pick=""
  for t in "$h"/temp*_input; do
    [ -r "$t" ] || continue
    lbl=$(cat "${t%_input}_label" 2>/dev/null)
    case "$lbl" in
      Composite) pick="$t"; break ;;
    esac
    [ -z "$pick" ] && pick="$t"
  done
  [ -n "$pick" ] || continue

  milli=$(cat "$pick" 2>/dev/null)
  [ -n "$milli" ] || continue
  lbl=$(cat "${pick%_input}_label" 2>/dev/null)

  # o device do hwmon é ancestral de /sys/block/<disco>
  for d in /sys/block/*; do
    b=$(basename "$d")
    case "$b" in loop*|ram*|zram*) continue ;; esac
    case "$(readlink -f "$d")" in
      "$dev"/*) printf 'TEMP\037%s\037%s\037%s\n' "$b" "$milli" "$lbl" ;;
    esac
  done
done
