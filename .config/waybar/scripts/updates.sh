#!/bin/sh
# Pending Arch updates via checkupdates (repo only, no AUR).
# Empty output hides the module; any checkupdates failure also
# hides it silently and is retried on the next poll.

list=$(checkupdates 2>/dev/null) || exit 0
[ -n "$list" ] || exit 0

count=$(printf '%s\n' "$list" | wc -l | tr -d ' ')
[ "$count" -gt 0 ] 2>/dev/null || exit 0

if [ "$count" -gt 99 ]; then
    display='99+'
else
    display="$count"
fi

names=$(printf '%s\n' "$list" | head -n 10 | cut -d' ' -f1)

if [ "$count" -gt 10 ]; then
    tooltip_raw=$(printf '%s\n…\n\nClick to update' "$names")
else
    tooltip_raw=$(printf '%s\n\nClick to update' "$names")
fi

# Escape for a JSON string: backslash, quote, newline -> \n
tooltip=$(printf '%s' "$tooltip_raw" | awk '
    BEGIN { ORS = "" }
    NR > 1 { printf "\\n" }
    {
        gsub(/\\/, "\\\\")
        gsub(/"/, "\\\"")
        printf "%s", $0
    }')

printf '{"text":"󰚰 %s","tooltip":"%s"}\n' "$display" "$tooltip"
