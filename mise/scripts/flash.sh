#!/usr/bin/env bash
set -euo pipefail

SCRIPT_FILE="$HOME/.config/mise/scripts/flash.sh"
TASK_FILE="$HOME/.config/mise/config.linux.toml"
TARGET_DIR="cross/target/thumbv8m.main-none-eabihf"

usage() {
  cat <<EOF
flash: flash bootloader + application + image trailer via cargo xtask

Usage:
  mise run flash_debug                 flash the debug build
  mise run flash_release               flash the release build
  mise run flash_debug -- --help       show this help
  flash.sh <debug|release>             run the script directly

Must be run from the root of the firmware project (where Cargo.toml lives).
Build the selected profile first; files are read from:
  $TARGET_DIR/<profile>/vps-bootloader.bin
  $TARGET_DIR/<profile>/vps-application.factory.signed.bin.head
  $TARGET_DIR/<profile>/vps-application.factory.signed.bin.tail

Script: $SCRIPT_FILE
Task:   $TASK_FILE (mise tasks "flash_debug", "flash_release")
EOF
}

# show help if requested anywhere in the args (mise appends extra args after the profile)
for arg in "$@"; do
  if [[ "$arg" == "-h" || "$arg" == "--help" ]]; then
    usage
    exit 0
  fi
done

profile="${1:-}"
if [[ "$profile" != "debug" && "$profile" != "release" ]]; then
  echo "error: profile must be 'debug' or 'release' (got '${profile}')" >&2
  echo >&2
  usage >&2
  exit 1
fi

# run from the directory mise was invoked in
cd "${MISE_ORIGINAL_CWD:-.}"

if [[ ! -f "Cargo.toml" ]]; then
  echo "you are not in a rust project." >&2
  exit 1
fi

dir="$TARGET_DIR/$profile"
bootloader="$dir/vps-bootloader.bin"
application="$dir/vps-application.factory.signed.bin.head"
trailer="$dir/vps-application.factory.signed.bin.tail"

missing=0
for f in "$bootloader" "$application" "$trailer"; do
  if [[ ! -f "$f" ]]; then
    echo "missing: $f" >&2
    missing=1
  fi
done
if [[ "$missing" -ne 0 ]]; then
  echo "build the $profile profile first." >&2
  exit 1
fi

cmd=(
  cargo xtask flash
  --bootloader "$bootloader"
  --application "$application"
  --image-trailer "$trailer"
)

echo "==> cargo flash $profile"
# print the exact command, shell-quoted so it can be copy-pasted
printf '$'
printf ' %q' "${cmd[@]}"
printf '\n'

"${cmd[@]}"
