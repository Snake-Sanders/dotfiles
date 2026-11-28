#!/usr/bin/env sh
# Show GNOME's wallpaper (Settings → Appearance) in sway, and follow changes live.
# GNOME keeps it in gsettings org.gnome.desktop.background; sway knows nothing about it.

pid=""

apply() {
  scheme=$(gsettings get org.gnome.desktop.interface color-scheme)
  key=picture-uri
  [ "$scheme" = "'prefer-dark'" ] && key=picture-uri-dark
  uri=$(gsettings get org.gnome.desktop.background "$key" | tr -d "'")
  [ -z "$uri" ] && uri=$(gsettings get org.gnome.desktop.background picture-uri | tr -d "'")
  file=$(printf '%s' "${uri#file://}" | sed 's/%20/ /g')

  case $(gsettings get org.gnome.desktop.background picture-options | tr -d "'") in
    scaled)    mode=fit ;;
    stretched) mode=stretch ;;
    centered)  mode=center ;;
    wallpaper) mode=tile ;;
    *)         mode=fill ;;   # zoom, spanned
  esac

  old=$pid
  if [ -f "$file" ]; then
    swaybg -o '*' -i "$file" -m "$mode" -c '#24273a' &
  else
    swaybg -o '*' -c '#24273a' &
  fi
  pid=$!
  # start the new one before killing the old one, so there's no flash
  [ -n "$old" ] && { sleep 0.5; kill "$old" 2>/dev/null; wait "$old" 2>/dev/null; }
}

trap '[ -n "$pid" ] && kill "$pid" 2>/dev/null; exit' INT TERM

apply
gsettings monitor org.gnome.desktop.background | while read -r _; do apply; done
