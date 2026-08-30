#!/usr/bin/env bash
# ~/.config/hypr/scripts/powermenu.sh

entries="⏻ Shutdown\n Reboot\n Logout\n Lock"

selected=$(echo -e "$entries" | wofi --dmenu --prompt "Power Menu" --width 250 --height 200)

case "$selected" in
    "⏻ Shutdown")
        systemctl poweroff
        ;;
     Reboot)
        systemctl reboot
        ;;
     Logout)
        hyprctl dispatch exit
        ;;
     Lock)
        hyprlock  # or swaylock, depending on what you use
        ;;
esac
