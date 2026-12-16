#!/usr/bin/env bash
# Speed test with curl against Cloudflare (no extra packages). 4 parallel
# streams each way. Saves to ~/.local/share/netstats/speedtest.csv
. "$(dirname "$0")/lib.sh"
APP="Speedtest"
mkdir -p "$DATA"
lock="$XDG_RUNTIME_DIR/speedtest.lock"
exec 9>"$lock"; flock -n 9 || { notify "A speed test is already running"; exit 0; }

notify -t 25000 "Measuring speed…" "Ping, download and upload (~30 s)"
ping=$(ping -c 5 -q 1.1.1.1 2>/dev/null | awk -F/ '/rtt|round-trip/{printf "%.0f", $5}')
# 4 parallel streams (Cloudflare caps a single download below 100 MB)
down=$(for i in 1 2 3 4; do curl -s -o /dev/null -m 12 -w '%{speed_download}\n' 'https://speed.cloudflare.com/__down?bytes=25000000' & done; wait)
down=$(awk '{s+=$1} END{print s+0}' <<<"$down")
head -c 10000000 /dev/urandom > "$XDG_RUNTIME_DIR/speedtest.bin"
up=$(for i in 1 2 3 4; do curl -s -o /dev/null -m 12 -w '%{speed_upload}\n' --data-binary @"$XDG_RUNTIME_DIR/speedtest.bin" 'https://speed.cloudflare.com/__up' & done; wait)
up=$(awk '{s+=$1} END{print s+0}' <<<"$up"); rm -f "$XDG_RUNTIME_DIR/speedtest.bin"
mbps() { awk -v b="${1:-0}" 'BEGIN{printf "%.1f", b*8/1000000}'; }
d=$(mbps "$down"); u=$(mbps "$up"); ping=${ping:-0}
defdev=$(ip route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
if [ "$(nmcli -t -f DEVICE,TYPE dev | awk -F: -v d="$defdev" '$1==d{print $2}')" = ethernet ]; then
    ssid=Ethernet
else
    ssid=$(nmcli -t -f ACTIVE,SSID dev wifi | awk -F: '$1=="yes"{sub(/^yes:/,""); print; exit}')
fi
echo "$(date +%s),${ssid//,/ },$ping,$d,$u" >> "$DATA/speedtest.csv"
notify "Speed test · ${ssid:-network}" "↓ $d Mbps   ↑ $u Mbps   ·   $ping ms"
