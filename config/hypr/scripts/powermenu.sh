#!/usr/bin/env bash

entries="⏻ Shutdown\n Reboot\n Logout\n Lock"

selected=$(echo -e "$entries" | wofi --dmenu --prompt "Power Menu" --width 250 --height 200)

case "$selected" in
    *Shutdown*)
        systemctl poweroff
        ;;
    *Reboot*)
        systemctl reboot
        ;;
    *Logout*)
        hyprctl dispatch exit
        ;;
    *Lock*)
	pactl set-sink-mute @DEFAULT_SINK@ 1 && hyprlock
	;;
    *)
        exit 1
        ;;
esac
