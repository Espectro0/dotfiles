#!/bin/sh
# Nvidia status without waking it up: only reads /sys (never calls nvidia-smi).
DEV=/sys/bus/pci/devices/0000:01:00.0
st=$(cat "$DEV/power/runtime_status" 2>/dev/null || echo unknown)
# A display plugged into the Nvidia's ports counts as a user
mon=$(cat "$DEV"/drm/card*/card*-*/status 2>/dev/null | grep -q '^connected' && echo Monitor)
apps=$(for p in /proc/[0-9]*; do ls -l "$p/fd" 2>/dev/null | grep -q '/dev/nvidia[0-9]' && cat "$p/comm"; done | sort -u | grep -v -x -E 'Hyprland|Xwayland')
users=$(printf '%s\n%s\n' "$mon" "$apps" | grep -v '^$' | paste -sd, | sed 's/,/, /g')
case "$st" in
  suspended) printf '{"text":"󰢮","class":"off","tooltip":"Nvidia: off (Intel only)"}\n' ;;
  *) printf '{"text":"󰢮","class":"on","tooltip":"Nvidia: %s%s"}\n' "$st" "${users:+\\nUsing it: $users}" ;;
esac
