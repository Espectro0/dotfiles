#!/usr/bin/env bash
# Avisa al bajar del 20 % y del 10 % (una vez cada umbral). Lo lanza bateria.timer.
bat=/sys/class/power_supply/BAT1
estado="${XDG_RUNTIME_DIR:-/tmp}/bateria-aviso"
pct=$(cat "$bat/capacity") || exit 0
if [ "$(cat "$bat/status")" != Discharging ] || [ "$pct" -gt 20 ]; then rm -f "$estado"; exit 0; fi
nivel=20; [ "$pct" -le 10 ] && nivel=10
[ "$(cat "$estado" 2>/dev/null)" = "$nivel" ] && exit 0
urg=normal; [ "$nivel" = 10 ] && urg=critical
notify-send -a Bateria -u "$urg" "Batería baja: $pct %" "Conecta el cargador" && echo "$nivel" > "$estado"
