#!/usr/bin/env bash
# Media panel: album art, song info, progress, controls. Stays open after
# play/skip so you can keep skipping; Esc or click outside closes it.
LOC="north"; WIDTH=640
. "$(dirname "$0")/lib.sh"
APP="Media"
P="%any"
pc() { playerctl -p "$P" "$@" 2>/dev/null; }

title=$(pc metadata title)
if [ -z "$title" ]; then
    row "󰎆" "Nothing playing" "Play something in Spotify, the browser or any player" ""
    pick "Media" >/dev/null; exit 0
fi
artist=$(pc metadata artist); album=$(pc metadata album)
player=$(pc metadata --format '{{playerName}}')
st=$(pc status); shuf=$(pc shuffle); loop=$(pc loop)
pos=$(pc position | cut -d. -f1); len=$(( $(pc metadata mpris:length || echo 0) / 1000000 ))
mmss() { printf '%d:%02d' $(( ${1:-0} / 60 )) $(( ${1:-0} % 60 )); }
bar=$(awk -v p="${pos:-0}" -v l="$len" 'BEGIN{n=(l>0)?int(p*32/l):0; for(i=0;i<32;i++) s=s (i<n?"━":"─"); print s}')

# Album art (Spotify gives an https URL; browsers a file:// one)
art="$HOME/.cache/rofi/cover.jpg"; url=$(pc metadata mpris:artUrl)
case "$url" in
    file://*) cp "${url#file://}" "$art" 2>/dev/null ;;
    http*)    [ "$url" != "$(cat "$art.url" 2>/dev/null)" ] && curl -s -m 3 -o "$art" "$url" && echo "$url" > "$art.url" ;;
    *)        cp "$HOME/.cache/rofi/launcher.jpg" "$art" ;;
esac
# Square crop so it never tiles or stretches
magick "$art" -gravity center -extent "%[fx:min(w,h)]x%[fx:min(w,h)]" -resize 300x300 "$art.sq.png" 2>/dev/null || cp "$art" "$art.sq.png"

# Card: cover on the left; song info + one row of icon buttons on the right
EH=1; SEL=2
THEME_EXTRA="mainbox { orientation: horizontal; children: [ imagebox, listbox ]; spacing: 16px; }
imagebox { expand: false; width: 150px; border-radius: 12px; background-image: url(\"$art.sq.png\", height); }
listbox { orientation: vertical; spacing: 12px; children: [ message, listview ]; }
message { padding: 12px 14px; }
listview { columns: 5; lines: 1; spacing: 8px; fixed-columns: true; flow: horizontal; }
element { padding: 8px 0; border-radius: 10px; }
element-text { horizontal-align: 0.5; font: \"JetBrainsMono Nerd Font 15\"; }"

on="#cba6f7"; off="#9a9a9a"
mesg="<span alpha='55%' size='small'>$(esc "${player^}") · $( [ "$st" = Playing ] && echo 'Playing' || echo 'Paused')</span>
<span size='large'><b>$(esc "$title")</b></span>
<span alpha='75%'>$(esc "${artist:-—}")</span><span alpha='45%'>$( [ -n "$album" ] && echo " · $(esc "$album")")</span>
<span color='$on'>$bar</span>  <span alpha='55%' size='small'>$(mmss "$pos") / $(mmss "$len")</span>"

ROWS=(); ACTS=()
btn() { ROWS+=("<span color='$1'>$2</span>"); ACTS+=("$3"); }
btn "$( [ "$shuf" = On ] && echo $on || echo $off)" "󰒟" shuffle
btn "#e6e6e6" "󰒮" previous
btn "$on" "$( [ "$st" = Playing ] && echo 󰏤 || echo 󰐊)" play-pause
btn "#e6e6e6" "󰒭" next
btn "$( [ "$loop" != None ] && [ -n "$loop" ] && echo $on || echo $off)" "$( [ "$loop" = Track ] && echo 󰑘 || echo 󰑖)" loop

act=$(pick "Media" "$mesg") || exit 0
case "$act" in
    play-pause|next|previous) pc "$act" ;;
    shuffle) pc shuffle toggle ;;
    loop) case "$loop" in None) pc loop Playlist ;; Playlist) pc loop Track ;; *) pc loop None ;; esac ;;
    *) exit 0 ;;
esac
sleep 0.4; exec "$0"
