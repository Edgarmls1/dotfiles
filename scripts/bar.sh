#!/bin/bash

state="${XDG_RUNTIME_DIR:-/tmp}/waybar-state"
mkdir -p "$state"
SIG=8

refresh() { pkill -RTMIN+$SIG -x waybar; }
expanded() { [ -e "$state/expanded" ]; }

case "$1" in
    toggle)
        if expanded; then rm -f "$state/expanded"; else : > "$state/expanded"; fi
        rm -f "$state/cpuprev"
        refresh
        ;;

    toggle-label)
        if expanded; then echo "[&lt;]"; else echo "[&lt;]"; fi
        ;;

    net)
        expanded || exit 0
        w=0; e=0
        for d in /sys/class/net/*; do
            [ -e "$d/device" ] || continue
            [ "$(cat "$d/operstate" 2>/dev/null)" = up ] || continue
            if [ -d "$d/wireless" ]; then w=1; else e=1; fi
        done
        if [ $e = 1 ]; then echo "[WIRED]"
        elif [ $w = 1 ]; then echo "[WIFI]"
        else echo "[NO LAN]"; fi
        ;;

    bt)
        expanded || exit 0
        bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' || exit 0
        n=$(bluetoothctl devices Connected 2>/dev/null | grep -c '^Device')
        if [ "$n" -gt 0 ]; then echo "[$n]"; else echo "[]"; fi
        ;;

    resmode)
        if [ "$(cat "$state/resmode" 2>/dev/null)" = mem ]; then
            echo cpu > "$state/resmode"
        else
            echo mem > "$state/resmode"
        fi
        rm -f "$state/cpuprev"
        refresh
        ;;

    res)
        expanded || exit 0
        if [ "$(cat "$state/resmode" 2>/dev/null)" = mem ]; then
            mem=$(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf "%d", (t-a)*100/t}' /proc/meminfo)
            echo "[MEM ${mem}%]"
            exit 0
        fi

        sample() {
            read -r _ u n s i w irq sirq st _ < /proc/stat
            idle=$((i+w)); total=$((u+n+s+i+w+irq+sirq+st))
        }

        if [ -r "$state/cpuprev" ]; then
            read -r pt pi < "$state/cpuprev"
        else
            sample; pt=$total; pi=$idle
            sleep 0.3
        fi
        sample
        echo "$total $idle" > "$state/cpuprev"

        dt=$((total-pt)); di=$((idle-pi))
        if [ $dt -gt 0 ]; then cpu=$(( 100*(dt-di)/dt )); else cpu=0; fi
        echo "[CPU ${cpu}%]"
        ;;
esac
