#!/bin/sh
get() {
  wpctl get-volume "$1" | awk '{
    printf "{\"vol\":%d,\"muted\":%s}", $2 * 100 + 0.5, ($3 == "[MUTED]") ? "true" : "false"
  }'
}

show() {
  printf '{"sink":%s,"source":%s}\n' "$(get @DEFAULT_AUDIO_SINK@)" "$(get @DEFAULT_AUDIO_SOURCE@)"
}

show
pactl subscribe | grep --line-buffered -E "on (sink|source|server) " | while read -r _; do
  show
done
