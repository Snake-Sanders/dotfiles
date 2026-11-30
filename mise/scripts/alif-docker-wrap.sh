#!/usr/bin/env bash
# Wraps the serial-port tools of an Alif SETOOLS directory so they run on Ubuntu 24.04
# userland in Docker, while callers keep running ./maintenance, ./app-write-mram, ...
#
# Why: the SETOOLS executables bundle Python 3.6, which fails on glibc >= 2.42
# (Ubuntu 26.04, current Arch) at non-standard baud rates such as 55000 (rev B4 parts):
#   termios.error: (22, 'Invalid argument')
#
# Each tool <name> is renamed to <name>.bin (unchanged) and replaced by a small script.
# Offline tools (app-gen-toc, app-sign-image, ...) work natively and are left alone.
#
# Usage: alif-docker-wrap.sh [--undo] <setools-dir>...
set -euo pipefail

SERIAL_TOOLS=(maintenance app-write-mram updateSystemPackage app-provision app-secure-debug tools-config)
MARKER="# alif-docker-wrap"

usage() {
    echo "Usage: mise run alif-wrap -- [--undo] <setools-dir>..." >&2
    exit 1
}

wrapper() {
    cat <<'EOF'
#!/bin/sh
# alif-docker-wrap: runs the original Alif binary (<this file>.bin) on Ubuntu 24.04 userland,
# because SETOOLS fails on glibc >= 2.42 at 55000 baud. Undo: mise run alif-wrap -- --undo <dir>
self=$(readlink -f "$0")
dir=$(dirname "$self")

# pass every USB serial port, so -c <port>, -d (discovery) and isp_config_data.cfg work as natively
devices=""
for d in /dev/ttyUSB* /dev/ttyACM*; do
    [ -e "$d" ] && devices="$devices --device=$d"
done
if [ -z "$devices" ]; then
    echo "$(basename "$self"): no USB serial port found (/dev/ttyUSB*, /dev/ttyACM*), is the UART dongle plugged in?" >&2
    exit 1
fi

# a terminal only for interactive use, so captured output stays byte-identical
if [ -t 0 ] && [ -t 1 ]; then t=-it; else t=-i; fi

# the tool directory and the caller's directory are mounted at their real paths
mounts="-v $dir:$dir"
[ "$PWD" != "$dir" ] && mounts="$mounts -v $PWD:$PWD"

exec docker run --rm $t --init \
    --user "$(id -u):$(id -g)" \
    --group-add "$(getent group dialout | cut -d: -f3)" \
    $devices -e HOME=/tmp \
    $mounts -w "$PWD" \
    ubuntu:24.04 "$self.bin" "$@"
EOF
}

is_wrapped() { grep -qs "^$MARKER" "$1"; }

undo=false
[[ ${1:-} == --undo ]] && { undo=true; shift; }
[[ $# -ge 1 ]] || usage

for dir in "$@"; do
    dir=$(readlink -f "$dir")
    [[ -f $dir/maintenance || -f $dir/maintenance.bin ]] || { echo "skip $dir: not a SETOOLS directory" >&2; continue; }
    echo "== $dir"
    for tool in "${SERIAL_TOOLS[@]}"; do
        path=$dir/$tool
        if $undo; then
            if [[ -f $path.bin ]] && is_wrapped "$path"; then
                mv -f "$path.bin" "$path"
                echo "  restored $tool"
            fi
        elif [[ -f $path ]] && ! is_wrapped "$path"; then
            mv "$path" "$path.bin"
            wrapper >"$path"
            chmod +x "$path"
            echo "  wrapped  $tool"
        elif is_wrapped "$path"; then
            wrapper >"$path"
            echo "  updated  $tool"
        fi
    done
done
