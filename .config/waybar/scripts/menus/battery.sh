#!/usr/bin/env bash
# Battery panel: charge, time, power draw, health, power profile.
. "$(dirname "$0")/lib.sh"

B=$(ls -d /sys/class/power_supply/BAT* | head -1)
cap=$(cat "$B/capacity"); st=$(cat "$B/status")
info=$(upower -i "$(upower -e | grep -m1 BAT)")
tte=$(awk -F': *' '/time to (empty|full)/{print $2; exit}' <<<"$info")
rate=$(awk -F': *' '/energy-rate/{printf "%.1f W", $2; exit}' <<<"$info")
health=$(awk -F': *' '/capacity:/{printf "%d%%", $2; exit}' <<<"$info")
cycles=$(cat "$B/cycle_count" 2>/dev/null)
case "$st" in Charging) est="Charging" ;; Discharging) est="Discharging" ;; Full) est="Full" ;; *) est="Plugged in" ;; esac
bar() { awk -v p="$1" 'BEGIN{n=int(p/5); for(i=0;i<20;i++) s=s (i<n?"█":"░"); print s}'; }
color='#a6e3a1'; [ "$cap" -le 30 ] && color='#f9e2af'; [ "$cap" -le 15 ] && color='#f38ba8'

mesg="<span color='$color'>$(bar "$cap")</span> <b>$cap%</b>
$(h 'Status')  $est${tte:+ · $tte}
$(h 'Power')   ${rate:-—}
$(h 'Health')  ${health:-—}${cycles:+ · $cycles cycles}"

# Modo térmico vía ~/.local/bin/modo (power-profiles-daemon está desactivado)
read -r cur _ < <("$HOME/.local/bin/modo" --raw 2>/dev/null)
for m in turbo normal ahorro; do
    case $m in turbo) i=󰓅; n="Turbo" ;; normal) i=󰾅; n="Balanced" ;; ahorro) i=󰌪; n="Power saver" ;; esac
    [ "$m" = "$cur" ] && s="Active" || s="Click to activate"
    row "$i" "$n" "$s" "$m"
done

act=$(pick "Battery" "$mesg") || exit 0
[ -n "$act" ] && "$HOME/.local/bin/modo" "$act"
