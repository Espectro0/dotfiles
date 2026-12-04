#!/usr/bin/env bash
# Bluetooth panel: power, scan, connect/disconnect, pair, forget.
. "$(dirname "$0")/lib.sh"
APP=Bluetooth
self="$0"

dev_icon() {
    case "$1" in
        audio-head*|audio-card) echo "󰋋" ;;
        input-mouse) echo "󰍽" ;;
        input-keyboard) echo "󰌌" ;;
        input-gaming) echo "󰊴" ;;
        phone) echo "󰏲" ;;
        computer) echo "󰌢" ;;
        *) echo "󰂯" ;;
    esac
}

forget_menu() {
    ROWS=(); ACTS=()
    while read -r _ mac name; do
        row "󰆴" "$name" "Forget this device" "$mac"
    done < <(bluetoothctl devices Paired)
    [ ${#ROWS[@]} -eq 0 ] && { notify "No paired devices"; exit 0; }
    mac=$(pick "Forget") || exit 0
    [ -n "$mac" ] && bluetoothctl remove "$mac" >/dev/null && notify "Device forgotten"
}

if [ "$(bluetoothctl show | awk '/Powered:/{print $2}')" != yes ]; then
    row "󰂲" "Bluetooth is off" "Click to turn on" "on"
    act=$(pick "Bluetooth" "$(h 'Status')  Off") || exit 0
else
    connected=0
    while read -r _ mac name; do
        info=$(bluetoothctl info "$mac")
        icon=$(dev_icon "$(awk '/Icon:/{print $2}' <<<"$info")")
        bat=$(awk -F'[()]' '/Battery Percentage/{print $2}' <<<"$info")
        if grep -q 'Connected: yes' <<<"$info"; then
            connected=$((connected+1))
            row "$icon" "$name" "Connected${bat:+ · battery $bat%} · click to disconnect" "disconnect $mac"
        elif grep -q 'Paired: yes' <<<"$info"; then
            row "$icon" "$name" "Paired · click to connect" "connect $mac"
        else
            row "$icon" "$name" "New · click to pair" "pair $mac"
        fi
    done < <(bluetoothctl devices)
    row "󰑐" "Scan for devices" "10 seconds" "scan"
    row "󰆴" "Forget a device…" "" "forget"
    row "󰂲" "Turn Bluetooth off" "" "off"
    row "󰒓" "Open manager" "Blueman" "blueman"
    adapter=$(bluetoothctl show | awk -F': ' '/Alias:/{print $2}')
    act=$(pick "Bluetooth" "$(h 'Status')   On · $connected connected
$(h 'Adapter')  $adapter") || exit 0
fi

case "$act" in
    on)  rfkill unblock bluetooth; bluetoothctl power on >/dev/null ;;
    off) bluetoothctl power off >/dev/null ;;
    connect\ *)
        notify "Connecting…"
        bluetoothctl connect "${act#* }" >/dev/null && notify "Connected" || notify -u critical "Could not connect" ;;
    disconnect\ *) bluetoothctl disconnect "${act#* }" >/dev/null && notify "Disconnected" ;;
    pair\ *)
        mac=${act#* }
        notify "Pairing…"
        if bluetoothctl --timeout 20 pair "$mac" >/dev/null && bluetoothctl trust "$mac" >/dev/null; then
            bluetoothctl connect "$mac" >/dev/null; notify "Paired and connected"
        else notify -u critical "Could not pair"; fi ;;
    scan)
        notify "Scanning for devices…" "10 seconds"
        bluetoothctl --timeout 10 scan on >/dev/null 2>&1
        exec "$self" ;;
    forget)  forget_menu ;;
    blueman) setsid -f blueman-manager >/dev/null 2>&1 ;;
esac
