#!/bin/bash

STATE="$HOME/.cache/video_wall"

if [ "$1" = "disable" ]; then
    hyprctl eval "hl.monitor({ output = 'HDMI-A-1', disabled = true })" # HDMI
elif [ "$1" = "enable" ]; then
    hyprctl eval "hl.monitor({ output = 'HDMI-A-1', disabled = false, mode = '1920x1200@60', position = '0x1080', scale = 1 })"

    if [ -f "$STATE" ]; then
        sleep 1
        pkill mpvpaper
        setsid mpvpaper -o "no-audio loop" ALL "$(cat "$STATE")" >/dev/null 2>&1 &
    fi
fi
