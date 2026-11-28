#!/usr/bin/env sh
# Power menu for sway (Super+Escape, waybar ⏻), shown with fuzzel's dmenu mode.
choice=$(printf '%s\n' \
  "  Lock" \
  "󰍃  Logout" \
  "󰤄  Suspend" \
  "  Reboot" \
  "  Shutdown" \
  | fuzzel --dmenu --prompt "power ❯ " --lines 5 --width 20)

case "$choice" in
  *Lock)     exec ~/.config/sway/scripts/power.sh lock ;;
  *Logout)   exec ~/.config/sway/scripts/power.sh logout ;;
  *Suspend)  exec ~/.config/sway/scripts/power.sh suspend ;;
  *Reboot)   exec ~/.config/sway/scripts/power.sh reboot ;;
  *Shutdown) exec ~/.config/sway/scripts/power.sh shutdown ;;
esac
