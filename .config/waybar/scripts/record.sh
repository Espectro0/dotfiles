#!/usr/bin/env bash
# Screen recorder for waybar (wf-recorder).
#   record.sh status  -> JSON for the bar (red indicator + timer while recording)
#   record.sh toggle  -> menu to start (screen / region, with or without audio), or stop
OUT="$HOME/Videos/Recordings"
RUN="$XDG_RUNTIME_DIR/recorder"
SIG=8   # waybar "signal" of custom/record

refresh() { pkill -RTMIN+$SIG -x waybar; }

case "${1:-status}" in
status)
    if pgrep -x wf-recorder >/dev/null; then
        s=$(( $(date +%s) - $(cat "$RUN.start" 2>/dev/null || date +%s) ))
        printf '{"text":"󰑋 %02d:%02d","class":"recording","tooltip":"Recording · click to stop"}\n' $((s/60)) $((s%60))
    else
        printf '{"text":"󰕧","class":"idle","tooltip":"Record screen"}\n'
    fi ;;
toggle)
    if pgrep -x wf-recorder >/dev/null; then
        pkill -INT -x wf-recorder
        while pgrep -x wf-recorder >/dev/null; do sleep 0.2; done
        rm -f "$RUN.start"; refresh
        f=$(cat "$RUN.file" 2>/dev/null)
        ( a=$(notify-send -a Recorder -i camera-video -A open="Open folder" "Recording saved" "${f/#$HOME/\~}")
          [ "$a" = open ] && xdg-open "$OUT" ) &
        exit 0
    fi
    if ! command -v wf-recorder >/dev/null; then
        notify-send -a Recorder -u critical "wf-recorder is missing" "Install it: sudo pacman -S wf-recorder"; exit 1
    fi
    . "$(dirname "$0")/menus/lib.sh"
    row "󰍹" "Full screen" "Current monitor" "screen"
    row "󰍹" "Full screen + audio" "With system sound" "screen audio"
    row "󰒅" "Region" "Select an area" "region"
    row "󰒅" "Region + audio" "" "region audio"
    act=$(pick "Record") || exit 0
    [ -z "$act" ] && exit 0
    args=()
    case "$act" in
        screen*) args+=(-o "$(hyprctl -j monitors | jq -r '.[] | select(.focused) | .name')") ;;
        region*) g=$(slurp) || exit 0; args+=(-g "$g") ;;
    esac
    [[ "$act" == *audio ]] && args+=(--audio="$(pactl get-default-sink).monitor")
    mkdir -p "$OUT"
    f="$OUT/recording-$(date +%Y%m%d-%H%M%S).mp4"
    echo "$f" > "$RUN.file"; date +%s > "$RUN.start"
    sleep 0.3   # let the panel fade out so it isn't in the video
    setsid -f wf-recorder "${args[@]}" -f "$f" >/dev/null 2>&1
    sleep 0.5; refresh
    notify-send -a Recorder -i camera-video "Recording started" "Click the red indicator to stop" ;;
esac
