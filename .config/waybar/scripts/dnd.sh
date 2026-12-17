#!/bin/sh
# Waybar DND indicator/toggle for mako notification modes.
# No args: emit JSON status (bell = notifications on, moon = DND active).
# "toggle": flip the do-not-disturb mode and refresh the module.

if [ "$1" = "toggle" ]; then
    makoctl mode -t do-not-disturb >/dev/null 2>&1 || exit 1
    pkill -RTMIN+9 waybar 2>/dev/null
    exit 0
fi

if makoctl mode 2>/dev/null | grep -qx 'do-not-disturb'; then
    printf '{"text":"","class":"dnd-on","tooltip":"Do Not Disturb: on\\nClick to enable notifications"}\n'
else
    printf '{"text":"","class":"dnd-off","tooltip":"Notifications: on\\nClick to enable Do Not Disturb"}\n'
fi
