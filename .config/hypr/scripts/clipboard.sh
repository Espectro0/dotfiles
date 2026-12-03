#!/usr/bin/env bash
# Historial del portapapeles con miniaturas (cliphist + rofi).
# Las imágenes se decodifican a ~/.cache/cliphist/thumbs y rofi las muestra como ícono
# (sintaxis "texto\0icon\x1f/ruta", ver rofi-dmenu(5) y rofi-thumbnails(5)).
thumbs="${XDG_CACHE_HOME:-$HOME/.cache}/cliphist/thumbs"
mkdir -p "$thumbs"

entries() {
    local line id rest re='^\[\[ binary data .* (png|jpg|jpeg|bmp|webp) ([0-9]+x[0-9]+) \]\]$'
    while IFS=$'\t' read -r id rest; do
        if [[ $rest =~ $re ]]; then
            local f="$thumbs/$id.${BASH_REMATCH[1]}"
            [ -s "$f" ] || printf '%s\t%s\n' "$id" "$rest" | cliphist decode > "$f"
            printf '%s\t󰋩  Image %s\0icon\x1f%s\n' "$id" "${BASH_REMATCH[2]}" "$f"
        else
            printf '%s\t%s\n' "$id" "$rest"
        fi
    done < <(cliphist list)
}

# Borra miniaturas de entradas que ya no están en el historial
for f in "$thumbs"/*; do
    [ -e "$f" ] || continue
    id=$(basename "${f%.*}")
    cliphist list | grep -q "^$id"$'\t' || rm -f "$f"
done

sel=$(entries | rofi -dmenu -show-icons -display-columns 2 -display-column-separator $'\t' \
        -p "󰅌" -theme "$HOME/.config/rofi/clipboard.rasi") || exit 0
[ -n "$sel" ] && printf '%s\n' "$sel" | cliphist decode | wl-copy
