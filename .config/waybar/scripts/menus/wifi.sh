#!/usr/bin/env bash
# Wi-Fi panel: connection info, IPs, signal history, speed test, networks.
WIDTH=440
. "$(dirname "$0")/lib.sh"
APP="Wi-Fi"
dir=$(dirname "$0")
mkdir -p "$DATA"

ifc=$(nmcli -t -f DEVICE,TYPE,STATE dev | awk -F: '$2=="wifi" && $3=="connected"{print $1; exit}')
[ -z "$ifc" ] && ifc=$(nmcli -t -f DEVICE,TYPE dev | awk -F: '$2=="wifi"{print $1; exit}')

public_ip() {   # cached 10 min so the panel opens fast
    local f="$DATA/public_ip"
    if [ ! -s "$f" ] || [ $(( $(date +%s) - $(stat -c %Y "$f") )) -gt 600 ]; then
        curl -s -m 3 https://api.ipify.org >"$f.tmp" && mv "$f.tmp" "$f"
    fi
    cat "$f" 2>/dev/null || echo "—"
}

history_menu() {
    ROWS=(); ACTS=()
    if [ -s "$DATA/speedtest.csv" ]; then
        while IFS=, read -r ts ssid ping down up; do
            row "󰓅" "↓ $down  ↑ $up Mbps · $ping ms" "$(date -d "@$ts" '+%a %d %b %H:%M') · $ssid"
        done < <(tail -n 12 "$DATA/speedtest.csv" | tac)
    else
        row "󰓅" "No speed tests yet" "Run one from the Wi-Fi menu"
    fi
    sig=$(tail -n 1440 "$DATA/signal.csv" 2>/dev/null)
    hour=$(tail -n 60 <<<"$sig" | cut -d, -f3)
    s1=$(spark <<<"$hour")
    stats=$(awk -F, '{n++; s+=$3; if($3==0)d++; if(min==""||$3<min)min=$3} END{if(n)printf "%d%% avg · %d%% min · %d min offline", s/n, min, d}' <<<"$sig")
    stats1=$(awk '{n++; s+=$1} END{if(n)printf "%d%% avg", s/n}' <<<"$hour")
    pick "History" "$(h 'Signal, last hour')  ${stats1:-no data}
<span font_size='large'>${s1:-—}</span>
$(h 'Last 24 h')  ${stats:-no data}" >/dev/null
}

networks_menu() {
    ROWS=(); ACTS=()
    notify -t 1500 "Scanning networks…"
    nmcli dev wifi rescan 2>/dev/null; sleep 1
    while IFS=: read -r inuse signal sec ssid; do
        ssid=${ssid//\\:/:}
        [ -z "$ssid" ] && continue
        lock=""; [ -n "$sec" ] && [ "$sec" != "--" ] && lock=" · 󰌾 $sec"
        mark=""; [ "$inuse" = "*" ] && mark=" · connected"
        row "$(sig_icon "$signal")" "$ssid" "$signal%$lock$mark" "$ssid"
    done < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan no | sort -t: -k2 -nr | awk -F: '!seen[$NF]++')
    ssid=$(pick "Networks") || exit 0
    [ -z "$ssid" ] && exit 0
    if nmcli -t -f NAME con show | grep -qxF "$ssid"; then
        nmcli con up id "$ssid" >/dev/null 2>&1 && notify "Connected to $ssid" || notify -u critical "Could not connect to $ssid"
    else
        pass=$(ask "Password for $ssid" pw)
        if nmcli dev wifi connect "$ssid" ${pass:+password "$pass"} >/dev/null 2>&1; then notify "Connected to $ssid"
        else notify -u critical "Could not connect to $ssid"; fi
    fi
}

sig_icon() { local s=$1; if [ "$s" -ge 80 ]; then echo 󰤨; elif [ "$s" -ge 60 ]; then echo 󰤥; elif [ "$s" -ge 40 ]; then echo 󰤢; elif [ "$s" -ge 20 ]; then echo 󰤟; else echo 󰤯; fi; }

case "${1:-}" in
    history) history_menu; exit ;;
    networks) networks_menu; exit ;;
esac

wifi_on=$(nmcli radio wifi)
cur=$(nmcli -t -f ACTIVE,SIGNAL,FREQ,RATE,SSID dev wifi 2>/dev/null | grep '^yes:' | head -1)
eth=$(nmcli -t -f DEVICE,TYPE,STATE dev | awk -F: '$2=="ethernet" && $3=="connected"{print $1; exit}')
defdev=$(ip route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
if [ -n "$eth" ] && { [ -z "$cur" ] || [ "$defdev" = "$eth" ]; }; then
    ifc=$eth
    lip=$(ip -4 -o addr show "$ifc" | awk '{print $4}' | head -1)
    gw=$(ip route show default dev "$ifc" | awk '{print $3; exit}')
    dns=$(nmcli -t -f IP4.DNS dev show "$ifc" | cut -d: -f2 | paste -sd' ')
    spd=$(cat "/sys/class/net/$ifc/speed" 2>/dev/null); [ "${spd:-0}" -gt 0 ] 2>/dev/null && spd="$spd Mbps" || spd="—"
    last=$(tail -n1 "$DATA/speedtest.csv" 2>/dev/null)
    if [ -n "$last" ]; then IFS=, read -r lts _ lping ldown lup <<<"$last"
        lastt="↓ $ldown ↑ $lup Mbps · $lping ms <span alpha='55%'>· $(date -d "@$lts" '+%H:%M')</span>"
    else lastt="—"; fi
    mesg="<b>Ethernet</b>  <span alpha='60%'>$ifc · link $spd</span>
$(h 'Local IP')   $lip
$(h 'Public IP')  $(public_ip)
$(h 'Gateway')    $gw
$(h 'DNS')        $dns
$(h 'Speed test') $lastt"
    row "󰓅" "Run speed test" "Download, upload and ping (~30 s)" "speedtest"
    row "󰄨" "History" "Speed tests and signal, last 24 h" "history"
    row "󰈂" "Disconnect" "$ifc" "disconnect"
elif [ -n "$cur" ]; then
    IFS=: read -r _ signal freq rate ssid <<<"$cur"
    ssid=${ssid//\\:/:}
    band="2.4 GHz"; [ "${freq%% *}" -ge 5000 ] 2>/dev/null && band="5 GHz"; [ "${freq%% *}" -ge 5925 ] 2>/dev/null && band="6 GHz"
    lip=$(ip -4 -o addr show "$ifc" | awk '{print $4}' | head -1)
    gw=$(ip route | awk '/^default/{print $3; exit}')
    dns=$(nmcli -t -f IP4.DNS dev show "$ifc" | cut -d: -f2 | paste -sd' ')
    last=$(tail -n1 "$DATA/speedtest.csv" 2>/dev/null)
    if [ -n "$last" ]; then IFS=, read -r lts _ lping ldown lup <<<"$last"
        lastt="↓ $ldown ↑ $lup Mbps · $lping ms <span alpha='55%'>· $(date -d "@$lts" '+%H:%M')</span>"
    else lastt="—"; fi
    s1=$(tail -n 20 "$DATA/signal.csv" 2>/dev/null | cut -d, -f3 | spark)
    mesg="<b>$(esc "$ssid")</b>  <span alpha='60%'>$signal% · $band · $rate</span>
<span font_size='large'>${s1}</span>  <span alpha='60%' size='small'>signal, last 20 min</span>
$(h 'Local IP')   $lip
$(h 'Public IP')  $(public_ip)
$(h 'Gateway')    $gw
$(h 'DNS')        $dns
$(h 'Speed test') $lastt"
    row "󰓅" "Run speed test" "Download, upload and ping (~30 s)" "speedtest"
    row "󰄨" "History" "Speed tests and signal, last 24 h" "history"
    row "󰤨" "Available networks" "Switch network" "networks"
    row "󰖪" "Disconnect" "$ssid" "disconnect"
elif [ "$wifi_on" = enabled ]; then
    mesg="$(h 'Status')  Wi-Fi on, not connected"
    row "󰤨" "Available networks" "Connect to a network" "networks"
    row "󰄨" "History" "" "history"
else
    mesg="$(h 'Status')  Wi-Fi off"
fi
if [ "$wifi_on" = enabled ]; then row "󰖪" "Turn Wi-Fi off" "" "off"; else row "󰖩" "Turn Wi-Fi on" "" "on"; fi
row "󰒓" "Advanced settings" "nmtui" "nmtui"

act=$(pick "Wi-Fi" "$mesg") || exit 0
case "$act" in
    speedtest)  "$dir/speedtest.sh" ;;
    history)    history_menu ;;
    networks)   networks_menu ;;
    disconnect) nmcli dev disconnect "$ifc" >/dev/null && notify "Disconnected" ;;
    off) nmcli radio wifi off ;;
    on)  nmcli radio wifi on ;;
    nmtui) setsid -f ghostty -e nmtui >/dev/null 2>&1 ;;
esac
