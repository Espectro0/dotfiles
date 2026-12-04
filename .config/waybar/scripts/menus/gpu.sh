#!/usr/bin/env bash
# Nvidia panel. Only calls nvidia-smi if the GPU is already awake (never wakes it up).
. "$(dirname "$0")/lib.sh"
DEV=/sys/bus/pci/devices/0000:01:00.0
st=$(cat "$DEV/power/runtime_status" 2>/dev/null || echo unknown)
apps=$(for p in /proc/[0-9]*; do ls -l "$p/fd" 2>/dev/null | grep -q '/dev/nvidia[0-9]' && cat "$p/comm"; done | sort -u | grep -v -x -E 'Hyprland|Xwayland')

if [ "$st" = suspended ]; then
    mesg="$(h 'Status')  <b>Off</b> · Intel only (saving battery)"
else
    q=$(nvidia-smi --query-gpu=name,temperature.gpu,utilization.gpu,memory.used,memory.total,power.draw --format=csv,noheader,nounits 2>/dev/null)
    IFS=, read -r name t u mu mt pw <<<"$q"
    mesg="<b>$(esc "${name# }")</b>
$(h 'Status')  Active
$(h 'Temp')    $(printf '%.0f' "$t")°C   $(h 'Usage') ${u# }%
$(h 'VRAM')    ${mu# } / ${mt# } MiB   $(h 'Power') ${pw# } W"
fi
mons=$(for c in "$DEV"/drm/card*/card*-*; do [ "$(cat "$c/status" 2>/dev/null)" = connected ] && { n=${c##*/}; echo "${n#card*-}"; }; done)
[ -n "$mons" ] && while read -r m; do row "󰍹" "Monitor $m" "On the Nvidia port · keeps it awake" ""; done <<<"$mons"
if [ -n "$apps" ]; then
    while read -r a; do row "󰢮" "$a" "Using the Nvidia GPU" ""; done <<<"$apps"
elif [ -z "$mons" ]; then
    row "󰢮" "Nothing is using it" "It powers off by itself to save battery" ""
fi
pick "GPU" "$mesg" >/dev/null
