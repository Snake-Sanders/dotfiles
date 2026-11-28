#!/usr/bin/env sh
# Screenshot → satty (annotate, then Enter/ctrl+c copies, ctrl+s saves).
# Usage: screenshot.sh region|window|screen
# satty comes from mise, which needs MISE_AUTO_ENV=1 for config.linux.toml (see tui-popup.sh).
export MISE_AUTO_ENV=1
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$PATH"

dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"

# when started from the launcher, give fuzzel a moment to close so it isn't in the shot
sleep 0.2

case "${1:-region}" in
  region)
    geom=$(slurp -d -b '#24273a66' -c '#8aadf4' -w 2) || exit 0 ;;
  window)
    # outline every visible window, click one to pick it
    geom=$(swaymsg -t get_tree | jq -r '
      .. | select(.pid? and .visible?)
      | "\(.rect.x+.window_rect.x),\(.rect.y+.window_rect.y) \(.window_rect.width)x\(.window_rect.height)"' \
      | slurp -r -b '#24273a66' -c '#8aadf4' -w 2) || exit 0 ;;
  screen)
    geom=$(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | "\(.rect.x),\(.rect.y) \(.rect.width)x\(.rect.height)"') ;;
  *) echo "usage: $0 region|window|screen" >&2; exit 1 ;;
esac

grim -g "$geom" - | satty \
  --filename - \
  --output-filename "$dir/screenshot-%Y%m%d-%H%M%S.png" \
  --copy-command wl-copy \
  --early-exit
