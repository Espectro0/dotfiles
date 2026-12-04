#!/bin/sh
# Hidden waybar module (prints nothing): logs Wi-Fi signal once a minute for the
# history in the Wi-Fi panel. Keeps the last 24 h.
f="$HOME/.local/share/netstats/signal.csv"
mkdir -p "${f%/*}"
line=$(nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi 2>/dev/null | grep '^yes:' | head -1)
sig=$(echo "$line" | cut -d: -f2); ssid=$(echo "$line" | cut -d: -f3- | tr ',' ' ')
echo "$(date +%s),$ssid,${sig:-0}" >> "$f"
[ "$(wc -l < "$f")" -gt 1500 ] && tail -n 1440 "$f" > "$f.tmp" && mv "$f.tmp" "$f"
echo ""
