#!/usr/bin/env bash
# Waybar "now playing" module. Follows MPRIS events (no polling). Works with any MPRIS player (Spotify, browser, mpv…).
# Prints nothing (module hidden) when there is no player.
P="%any"
playerctl -p "$P" --follow metadata --format '{{status}}	{{artist}}	{{title}}' 2>/dev/null |
while IFS=$'\t' read -r st artist title; do
    if [ -z "$title" ]; then echo; continue; fi
    case "$st" in Playing) icon="󰏤"; cls=playing ;; *) icon="󰐊"; cls=paused ;; esac
    text="$title${artist:+ · $artist}"
    [ ${#text} -gt 42 ] && text="${text:0:41}…"
    jq -cn --arg t "$icon  $text" --arg c "$cls" '{text: $t, class: $c}'
done
