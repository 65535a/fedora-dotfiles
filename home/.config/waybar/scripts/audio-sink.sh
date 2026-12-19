#!/bin/bash
# usage: audio-sink.sh status | next | menu

sinks() {
  pw-dump | jq -r '.[] | select(.info.props["media.class"]=="Audio/Sink") | "\(.id)\t\(.info.props["node.description"] // .info.props["node.name"])"'
}
default_id() {
  wpctl inspect @DEFAULT_AUDIO_SINK@ | awk 'NR==1{gsub(",","",$2); print $2}'
}

case "$1" in
  status)
    info=$(wpctl inspect @DEFAULT_AUDIO_SINK@)
    desc=$(echo "$info" | sed -n 's/.*node.description = "\(.*\)"/\1/p' | head -1)
    if echo "$info" | grep -qiE 'bluez_output|api.bluez5'; then
      alt=bluetooth
    elif echo "$desc" | grep -qiE "scarlett|focusrite|usb"; then
      alt=usb
    else
      alt=internal
    fi
    jq -nc --arg a "$alt" --arg t "Output: $desc" '{alt:$a, tooltip:$t, class:$a}' ;;
  next)
    mapfile -t ids < <(sinks | cut -f1)
    cur=$(default_id)
    next=${ids[0]}
    for i in "${!ids[@]}"; do
      [ "${ids[$i]}" = "$cur" ] && next=${ids[$(( (i+1) % ${#ids[@]} ))]}
    done
    wpctl set-default "$next"
    pkill -RTMIN+11 waybar ;;
  menu)
    choice=$(sinks | cut -f2 | fuzzel --dmenu --prompt "Output: ")
    [ -z "$choice" ] && exit 0
    id=$(sinks | awk -F'\t' -v d="$choice" '$2==d{print $1}' | head -1)
    [ -n "$id" ] && wpctl set-default "$id"
    pkill -RTMIN+11 waybar ;;
esac
