#!/bin/sh
kind=$1

case $kind in
  vol|mic)
    dev=@DEFAULT_AUDIO_SINK@
    [ "$kind" = mic ] && dev=@DEFAULT_AUDIO_SOURCE@
    set -- $(wpctl get-volume "$dev")
    val=$(awk -v v="$2" 'BEGIN { printf "%d", v * 100 + 0.5 }')
    muted=false
    [ "$3" = "[MUTED]" ] && muted=true
    ;;
  lum)
    val=$(brightnessctl -m | cut -d, -f4 | tr -d %)
    muted=false
    ;;
  *)
    exit 1
    ;;
esac

eww update osd_kind="$kind" osd_val="$val" osd_muted="$muted"
eww open osd >/dev/null 2>&1

token="${XDG_RUNTIME_DIR:-/tmp}/eww-osd"
mine=$(date +%s%N)
echo "$mine" > "$token"
(sleep 1.5; [ "$(cat "$token")" = "$mine" ] && eww close osd >/dev/null 2>&1) &
