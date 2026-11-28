#!/usr/bin/env sh
# Power actions, shared by powermenu.sh and the launcher entries in sway/applications.
# Usage: power.sh lock|logout|suspend|reboot|shutdown
# Logout/reboot/shutdown ask first, so a mistyped launcher search can't end the session.

confirm() {
  answer=$(printf 'No\nYes\n' | fuzzel --dmenu --prompt "$1? " --lines 2 --width 24)
  [ "$answer" = "Yes" ]
}

case "$1" in
  lock)     swaylock -f -c 24273a ;;
  logout)   confirm "Log out"  && swaymsg exit ;;
  suspend)  systemctl suspend ;;
  reboot)   confirm "Reboot"   && systemctl reboot ;;
  shutdown) confirm "Shut down" && systemctl poweroff ;;
  *) echo "usage: $0 lock|logout|suspend|reboot|shutdown" >&2; exit 1 ;;
esac
