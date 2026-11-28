#!/usr/bin/env sh
# Open a TUI in a floating, centered ghostty popup (see the tui.popup rule in sway/config).
# Usage: tui-popup.sh <name> <command> [args...]
# The session isn't started from zsh, so give it the mise env from ~/.zshenv:
# MISE_AUTO_ENV=1 makes mise load config.linux.toml, where wiremix/bluetui live.
export MISE_AUTO_ENV=1
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$PATH"
name=$1; shift
exec ghostty --class="tui.popup.$name" --confirm-close-surface=false -e "$@"
