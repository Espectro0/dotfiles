#!/usr/bin/env bash
# Shared helpers for the waybar rofi panels.
#   row ICON TITLE [SUBTITLE] [ACTION]   add a row (ACTION is returned by `pick`)
#   pick TITLE [MESG]                    show the panel, echo the chosen ACTION
# Clicking a bar module again while a panel is open just closes it.

THEME="$HOME/.config/rofi/panel.rasi"
DATA="$HOME/.local/share/netstats"
ROWS=()
ACTS=()
LOC="${LOC:-north east}"   # panel position: north east | north west | north

esc() { local s=${1//&/&amp;}; s=${s//</&lt;}; s=${s//>/&gt;}; printf '%s' "${s//|/¦}"; }

row() {
    local title; title=$(esc "$2")
    if [ -n "${3:-}" ]; then
        ROWS+=("$1   <b>$title</b>"$'\n'"<span size='small' alpha='60%'>     $(esc "$3")</span>")
    else
        ROWS+=("$1   $title")
    fi
    ACTS+=("${4:-}")
}

# Section heading inside the message box
h() { printf "<span alpha='55%%'>%s</span>" "$1"; }

pick() {
    pkill -x rofi && exit 0
    local IFS='|' i extra=()
    [ -n "${2:-}" ] && extra=(-mesg "$2")
    [ -n "${SEL:-}" ] && extra+=(-selected-row "$SEL")
    [ -n "${MON:-}" ] && extra+=(-m "$MON")   # force a monitor (e.g. MON=eDP-1)
    local xo=-8; [[ $LOC == *west ]] && xo=8; [[ $LOC == north ]] && xo=0
    # THEME_EXTRA: optional rasi snippet a panel can add (e.g. an image box)
    i=$(printf '%s' "${ROWS[*]}" | rofi -dmenu -i -markup-rows -sep "|" -eh ${EH:-2} -format i -no-custom \
            -theme "$THEME" -theme-str "window { location: $LOC; anchor: $LOC; x-offset: ${xo}px; width: ${WIDTH:-380}px; } ${THEME_EXTRA:-}" \
            -p "$1" "${extra[@]}") || exit 0
    [ -n "$i" ] && printf '%s' "${ACTS[$i]}"
}

# Small rofi prompt for text input (e.g. Wi-Fi password)
ask() {
    local extra=(); [ -n "${2:-}" ] && extra=(-password)
    rofi -dmenu -theme "$THEME" -theme-str 'listview { enabled: false; } entry { placeholder: ""; }' \
        -p "$1" "${extra[@]}" </dev/null
}

notify() { notify-send -a "${APP:-Panel}" "$@"; }

# Sparkline from numbers 0-100 on stdin
spark() {
    awk 'BEGIN{split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █",c," ")} {v=int($1/12.5)+1; if(v>8)v=8; if(v<1)v=1; s=s c[v]} END{print s}'
}
