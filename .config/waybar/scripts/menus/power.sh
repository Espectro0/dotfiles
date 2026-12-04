#!/usr/bin/env bash
# Power panel (same actions as the old GTK menu).
. "$(dirname "$0")/lib.sh"
row "󰌾" "Lock" "" "loginctl lock-session"
row "󰤄" "Sleep" "" "systemctl suspend"
row "󰍃" "Log out" "" "uwsm stop"
row "󰜉" "Reboot" "" "systemctl reboot"
row "󰐥" "Shut down" "" "systemctl poweroff"
act=$(pick "Power" "$(h 'Uptime')  $(uptime -p | sed 's/^up //')") || exit 0
[ -n "$act" ] && $act
