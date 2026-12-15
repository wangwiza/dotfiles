#!/bin/sh
# Emoji picker. Uses rofimoji when available; otherwise a rofi list that
# copies the selected emoji with wl-copy (no typing tool is installed).
# Run with --dump to print the generated list instead of opening rofi.

cache="${XDG_CACHE_HOME:-$HOME/.cache}/hypr-emoji.txt"

build_cache() {
    [ -s "$cache" ] && return
    mkdir -p "$(dirname "$cache")"
    python3 - "$cache" <<'PY'
import sys
import unicodedata

ranges = [
    (0x1F300, 0x1F5FF),
    (0x1F600, 0x1F64F),
    (0x1F680, 0x1F6FF),
    (0x1F900, 0x1F9FF),
    (0x1FA70, 0x1FAFF),
    (0x2600, 0x26FF),
    (0x2700, 0x27BF),
]

rows = []
for low, high in ranges:
    for codepoint in range(low, high + 1):
        char = chr(codepoint)
        try:
            name = unicodedata.name(char)
        except ValueError:
            continue
        rows.append(f"{char}\t{name.title()}")

with open(sys.argv[1], "w", encoding="utf-8") as handle:
    handle.write("\n".join(rows) + "\n")
PY
}

if [ "$1" = "--dump" ]; then
    build_cache
    cat "$cache"
    exit 0
fi

if command -v rofimoji >/dev/null 2>&1; then
    if command -v wtype >/dev/null 2>&1 || command -v ydotool >/dev/null 2>&1; then
        exec rofimoji --action type
    fi
    exec rofimoji --action copy
fi

build_cache

chosen=$(rofi -dmenu -i -p "Emoji" -display-columns 2 < "$cache")
[ -z "$chosen" ] && exit 0

printf '%s' "$chosen" | cut -f1 | tr -d '\n' | wl-copy
notify-send -t 800 "Emoji" "Copied to clipboard"
