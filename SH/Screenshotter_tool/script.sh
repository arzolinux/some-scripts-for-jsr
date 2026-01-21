#!/usr/bin/env bash

#ss script 
set -euo pipefail


for cmd in grim slurp wl-copy notify-send hyprctl magick; do
    command -v "$cmd" &>/dev/null || {
        echo "Missing dependency: $cmd" >&2
        exit 1
    }
done

OUTDIR="${2:-$HOME/Pictures/Screenshots}"
mkdir -p "$OUTDIR"

FILE="$OUTDIR/$(date +%Y%m%d_%H%M%S).png"
TMP=$(mktemp --suffix=.png)
trap 'rm -f "$TMP"' EXIT

show_help() {
cat <<EOF
Usage: $0 [full|window|color] [output_dir]

Modes:
  (none)   Select area
  whole    Full screen
  window   Active window
  color    Pick color (hex copied)

Environment options:
  WATERMARK=1
  WATERMARK_TEXT="text"
  WATERMARK_POS=southeast
  WATERMARK_SIZE=28
  WATERMARK_BG="#00000080"
EOF
}

post() {
    if [[ "${WATERMARK:-}" == "1" ]]; then
        magick "$FILE" \
            -gravity "${WATERMARK_POS:-southeast}" \
            -pointsize "${WATERMARK_SIZE:-28}" \
            -fill white -undercolor "${WATERMARK_BG:-#00000080}" \
            -annotate +20+20 "${WATERMARK_TEXT:-$(date '+%Y-%m-%d %H:%M')}" \
            "$FILE"
    fi

    wl-copy < "$FILE"
    notify-send -i "$FILE" "Screenshot saved" "$(basename "$FILE")"

    command -v cliphist &>/dev/null && cliphist store < "$FILE"
}

capture_full() {
    grim "$FILE"
    post
}

capture_selection() {
    grim -g "$(slurp)" "$FILE"
    post
}

capture_window() {
    win=$(hyprctl activewindow -j | jq -r '.at + .size | "\(.[0]),\(.[1]) \(.[2])x\(.[3])"')
    grim -g "$win" "$FILE"
    post
}

colorpicker() {
    grim -g "$(slurp)" "$TMP"
    hex=$(magick "$TMP" -scale 1x1\! -format "#%[hex:p{0,0}]" info:)
    echo "$hex" | wl-copy
    notify-send "Color picked" "$hex"
}

case "${1:-}" in
    -h|--help) show_help ;;
    full)      capture_full ;;
    window)    capture_window ;;
    color*)    colorpicker ;;
    *)         capture_selection ;;
esac
