#!/usr/bin/env bash
# Clipboard history with image thumbnails (cliphist + rofi).
# Images are decoded to ~/.cache/cliphist/thumbs and rofi shows them as icons
# (syntax "texto\0icon\x1f/ruta", see rofi-dmenu(5) and rofi-thumbnails(5)).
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

# Remove thumbnails of entries no longer in the history
for f in "$thumbs"/*; do
    [ -e "$f" ] || continue
    id=$(basename "${f%.*}")
    cliphist list | grep -q "^$id"$'\t' || rm -f "$f"
done

sel=$(entries | rofi -dmenu -show-icons -display-columns 2 -display-column-separator $'\t' \
        -p "󰅌" -theme "$HOME/.config/rofi/clipboard.rasi") || exit 0

# Commands typed in the search box (Enter when nothing matches, or Ctrl+Enter)
case "$sel" in
    /clear)
        cliphist wipe
        rm -f "$thumbs"/*
        notify-send -a Clipboard "Clipboard cleared" "History and image previews deleted"
        exit 0 ;;
esac

# Only real history entries ("<id>\t…") get copied; other typed text is ignored
[[ $sel =~ ^[0-9]+$'\t' ]] && printf '%s\n' "$sel" | cliphist decode | wl-copy
