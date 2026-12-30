#!/usr/bin/env bash
# Acciones de los atajos de teclado (ver hyprland.lua).
set -o pipefail

aviso() { notify-send -a Atajos "$@"; }
necesita() {
    local c
    for c in "$@"; do
        command -v "$c" >/dev/null || { aviso "Falta instalar $c" "sudo pacman -S $c"; exit 1; }
    done
}
# Indicador de volumen/brillo: una sola notificación que se reemplaza
osd() {
    notify-send -a osd -t 1200 -h string:x-canonical-private-synchronous:osd \
        ${2:+-h int:value:"$2"} "$1"
}

case "${1:-}" in
    vol-up|vol-down|vol-mute)
        case "$1" in
            vol-up)   wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
            vol-down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
            vol-mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
        esac
        estado=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
        pct=$(awk '{printf "%d", $2*100+0.5}' <<<"$estado")
        if [[ $estado == *MUTED* ]]; then osd "󰝟  Silencio" 0; else osd "󰕾  Volumen $pct%" "$pct"; fi ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        if [[ $(wpctl get-volume @DEFAULT_AUDIO_SOURCE@) == *MUTED* ]]; then osd "󰍭  Micrófono apagado"; else osd "󰍬  Micrófono activo"; fi ;;
    bri-up|bri-down)
        paso=5%+; [ "$1" = bri-down ] && paso=5%-
        pct=$(brightnessctl -m -e4 -n2 set "$paso" | cut -d, -f4)
        osd "󰃠  Brillo $pct" "${pct%\%}" ;;
    captura-editar)
        necesita satty
        dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
        zona=$(slurp) || exit 0
        grim -g "$zona" - | satty --filename - --copy-command wl-copy \
            --output-filename "$dir/$(date +%Y%m%d-%H%M%S).png" ;;
    color)
        necesita hyprpicker
        c=$(hyprpicker -a) && [ -n "$c" ] && aviso "Color copiado" "$c" ;;
    ocr)
        necesita tesseract
        zona=$(slurp) || exit 0
        texto=$(grim -g "$zona" - | tesseract - - -l spa+eng 2>/dev/null) \
            || { aviso "OCR falló" "¿Instalaste tesseract-data-spa y tesseract-data-eng?"; exit 1; }
        [ -n "$texto" ] || { aviso "OCR" "No se encontró texto"; exit 0; }
        printf '%s' "$texto" | wl-copy && aviso "Texto copiado" ;;
    emoji)
        necesita rofimoji
        pkill -x rofi && exit 0
        rofimoji --action copy \
            --selector-args "-theme $HOME/.config/rofi/clipboard.rasi -theme-str 'entry{placeholder:\"Buscar emoji\";}'" ;;
    no-molestar)
        if makoctl mode | grep -qx do-not-disturb; then
            makoctl mode -r do-not-disturb; osd "󰂚  Notificaciones activadas"
        else
            makoctl mode -a do-not-disturb; osd "󰂛  No molestar"
        fi ;;
    luz-nocturna)
        if pkill -x hyprsunset; then osd "󰖨  Luz nocturna apagada"
        else setsid -f hyprsunset -t 4000 >/dev/null 2>&1; osd "󰖔  Luz nocturna"; fi ;;
    modo)
        if "$HOME/.local/bin/modo" siguiente; then
            read -r actual _ < <("$HOME/.local/bin/modo" --raw); osd "󰓅  Modo $actual"
        else aviso "No se pudo cambiar el modo"; fi ;;
    chuleta)
        pkill -x rofi && exit 0
        hyprctl binds -j | jq -r '
            def mods: [ (if (./64|floor)%2==1 then "Super" else empty end),
                        (if (./4|floor)%2==1 then "Ctrl" else empty end),
                        (if (./8|floor)%2==1 then "Alt" else empty end),
                        (if .%2==1 then "Shift" else empty end) ];
            .[] | select(.has_description)
            | ((.modmask|mods) + [.key] | join(" + ")) as $k
            | "\($k)\t\(.description)"' \
        | column -t -s $'\t' -o '    ' \
        | rofi -dmenu -i -p "Atajos" -theme "$HOME/.config/rofi/panel.rasi" \
              -theme-str 'window { location: center; anchor: center; x-offset: 0; y-offset: 0; width: 1000px; } listview { columns: 2; lines: 22; spacing: 4px; } element { padding: 4px 10px; }' >/dev/null ;;
    *) echo "uso: atajo.sh ACCIÓN" >&2; exit 2 ;;
esac
