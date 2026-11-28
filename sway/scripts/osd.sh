#!/usr/bin/env sh
# Volume / mic / brightness keys, with a mako popup showing the level (like Ubuntu's OSD).
# Usage: osd.sh volume-up|volume-down|volume-mute|mic-mute|brightness-up|brightness-down
# Uses wpctl (PipeWire) and brightnessctl.

# remember the popup's id, so the next key press updates it instead of stacking a new one
IDFILE="${XDG_RUNTIME_DIR:-/tmp}/sway-osd.id"

notify() { # icon text [percent]
  id=$(cat "$IDFILE" 2>/dev/null || echo 0)
  if [ -n "$3" ]; then
    notify-send -p -a osd -r "$id" -t 1500 -i "$1" -h "int:value:$3" "$2" > "$IDFILE"
  else
    notify-send -p -a osd -r "$id" -t 1500 -i "$1" "$2" > "$IDFILE"
  fi
}

vol() { # prints "<percent> <muted:0|1>"
  wpctl get-volume "$1" | awk '{printf "%d %d\n", $2*100+0.5, ($3=="[MUTED]")}'
}

case "$1" in
  volume-up)   wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
  volume-down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
  volume-mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  mic-mute)    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
  brightness-up)   brightnessctl -q set 5%+ ;;
  brightness-down) brightnessctl -q --min-value=1% set 5%- ;;   # never go fully black
  *) echo "usage: $0 volume-up|volume-down|volume-mute|mic-mute|brightness-up|brightness-down" >&2; exit 1 ;;
esac

case "$1" in
  volume-*)
    set -- $(vol @DEFAULT_AUDIO_SINK@)
    if [ "$2" = 1 ]; then notify audio-volume-muted "Muted" 0
    else notify audio-volume-high "Volume $1%" "$1"; fi ;;
  mic-mute)
    set -- $(vol @DEFAULT_AUDIO_SOURCE@)
    if [ "$2" = 1 ]; then notify microphone-sensitivity-muted "Microphone muted"
    else notify audio-input-microphone "Microphone on"; fi ;;
  brightness-*)
    p=$(brightnessctl -m | cut -d, -f4 | tr -d %)
    notify display-brightness "Brightness $p%" "$p" ;;
esac
