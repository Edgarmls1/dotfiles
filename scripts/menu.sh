#!/bin/bash

DEV_DIR="$HOME/dev"
STATE="$HOME/.cache/video_wall"
TERMINAL="${TERMINAL:-wezterm}"
WALL_CONF="$HOME/.config/hypr/hyprpaper.conf"
WALL_DIR="$HOME/dotfiles/wallpapers"

case $1 in
    app)  icon=$'\uf04b' ;;
    sys)  icon=$'\uf011' ;;
    wall) icon=$'\uf03e' ;;
    dev)  icon=$'\uf121' ;;
esac

BEMENU_OPTS=(-i -c -l 5 -W 0.2 -p "$icon" -H 23
    --fn "Hack Nerd Font 10"
    --tb "#000000" --tf "#ffffff"
    --fb "#000000" --ff "#ffffff"
    --cb "#000000" --cf "#ffffff"
    --nb "#000000" --nf "#777777"
    --hb "#000000" --hf "#ffffff"
    --fbb "#000000" --fbf "#777777"
    --sb "#000000" --sf "#ffffff"
    --ab "#000000" --af "#777777"
    --scb "#000000" --scf "#ffffff")

menu() { bemenu "${BEMENU_OPTS[@]}"; }

case $1 in
    app)
        j4-dmenu-desktop --dmenu="bemenu ${BEMENU_OPTS[*]@Q}"
        ;;
    sys)
        case "$(printf '%s\n' shutdown reboot logout lock suspend | menu)" in
            shutdown) shutdown now ;;
            reboot)   shutdown -r now ;;
            logout)   loginctl terminate-user "$USER" ;;
            lock)     hyprlock ;;
            suspend)  hyprlock & sleep 1; systemctl suspend ;;
            *)        exit 1 ;;
        esac
        ;;
    wall)
        paper=$(find "$WALL_DIR" -maxdepth 1 -type f -printf '%f\n' | sort | menu)
        [ -z "$paper" ] && exit 1
        killall mpvpaper 2> /dev/null
        if [[ $paper == *.mp4 ]]; then
            echo "$WALL_DIR/$paper" > "$STATE"
            sed -i -E "s|wallpapers/.*|wallpapers/blank.png|g" "$WALL_CONF"
            pkill hyprpaper
            setsid -f mpvpaper -o "no-audio loop panscan=1.0" ALL "$WALL_DIR/$paper" >/dev/null 2>&1 &
        else
            rm -f "$STATE"
            sed -i -E "s|wallpapers/.*|wallpapers/$paper|g" "$WALL_CONF"
            pkill hyprpaper
            setsid hyprpaper >/dev/null 2>&1 &
        fi
        ;;
    dev)
       sel=$(find "$DEV_DIR" -mindepth 2 -maxdepth 2 -type d ! -name '.*' -printf '%P\n' | sort | menu)
       [ -z "$sel" ] && exit 1
       setsid "$TERMINAL" start --cwd "$DEV_DIR/$sel" >/dev/null 2>&1 & 
       ;; 
esac
