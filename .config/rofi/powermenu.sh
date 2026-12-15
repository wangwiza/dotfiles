#!/bin/sh
# Session menu for Hyprland under uwsm, launched from Hyprland with SUPER+Escape.
# No Lock entry: no locker (hyprlock/swaylock/waylock/gtklock) is installed.
# Logout uses `uwsm stop` so the graphical session units come down in order.

chosen=$(printf '%s\n' "Suspend" "Logout" "Reboot" "Shutdown" | rofi -dmenu -i -p "Session")

case "$chosen" in
    Suspend)  exec systemctl suspend ;;
    Logout)   exec uwsm stop ;;
    Reboot)   exec systemctl reboot ;;
    Shutdown) exec systemctl poweroff ;;
esac
