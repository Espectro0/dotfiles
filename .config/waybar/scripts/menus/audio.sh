#!/usr/bin/env bash
# Audio panel: volume, mute, output/input device.
. "$(dirname "$0")/lib.sh"

vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2*100}')
muted=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED && echo yes)
mic=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | awk '{printf "%d", $2*100}')
micmuted=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED && echo yes)
dsink=$(pactl get-default-sink); dsrc=$(pactl get-default-source)
bar() { awk -v p="$1" 'BEGIN{if(p>100)p=100; n=int(p/5); for(i=0;i<20;i++) s=s (i<n?"█":"░"); print s}'; }

mesg="$(h 'Output')  <span color='#cba6f7'>$(bar "$vol")</span> $vol%${muted:+ (muted)}
$(h 'Mic   ')  <span color='#89b4fa'>$(bar "$mic")</span> $mic%${micmuted:+ (muted)}"

if [ -n "$muted" ]; then row "󰕾" "Unmute" "" "mute"; else row "󰝟" "Mute" "" "mute"; fi
if [ -n "$micmuted" ]; then row "󰍬" "Unmute mic" "" "micmute"; else row "󰍭" "Mute mic" "" "micmute"; fi
while IFS=$'\t' read -r name desc; do
    [ "$name" = "$dsink" ] && s="In use" || s="Click to use"
    row "󰓃" "$desc" "Output · $s" "sink $name"
done < <(pactl --format=json list sinks | jq -r '.[] | [.name, .description] | @tsv')
while IFS=$'\t' read -r name desc; do
    [ "$name" = "$dsrc" ] && s="In use" || s="Click to use"
    row "󰍬" "$desc" "Input · $s" "source $name"
done < <(pactl --format=json list sources | jq -r '.[] | select(.monitor_source == "") | [.name, .description] | @tsv')
row "󰒓" "Mixer" "pavucontrol" "mixer"

act=$(pick "Audio" "$mesg") || exit 0
case "$act" in
    mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    micmute) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
    sink\ *) pactl set-default-sink "${act#* }" ;;
    source\ *) pactl set-default-source "${act#* }" ;;
    mixer) setsid -f pavucontrol >/dev/null 2>&1 ;;
esac
