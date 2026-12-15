#!/bin/sh
# Show the live keybinds that carry a description in a rofi list.
# Run with --dump to print the list instead of opening rofi.

list=$(hyprctl binds -j | python3 -c '
import json, sys

mask = {1: "SHIFT", 4: "CTRL", 8: "ALT", 64: "SUPER"}
special = {"mouse:272": "LMB", "mouse:273": "RMB"}

rows = []
for bind in json.load(sys.stdin):
    description = (bind.get("description") or "").strip()
    if not description:
        continue
    mods = " + ".join(name for bit, name in mask.items() if bind.get("modmask", 0) & bit)
    key = special.get(bind.get("key", ""), bind.get("key", ""))
    combo = (mods + " + " + key).strip(" +")
    rows.append((combo, description))

rows.sort(key=lambda row: (row[0].lower(), row[1].lower()))
for combo, description in rows:
    print(f"{combo:32} {description}")
')

if [ "$1" = "--dump" ]; then
    printf '%s\n' "$list"
else
    printf '%s\n' "$list" | rofi -dmenu -i -p "Keybinds"
fi
