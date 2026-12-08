#!/bin/sh
# Run from a brightness key binding. QP observes the resulting kernel event.
set -eu
connector=${1:-}
direction=${2:-}
device_override=${3:-}
case "$direction" in up|down) ;; *) exit 2 ;; esac

# Key repeat launches independent processes. Read and write under the same
# lock so each press uses the last committed level.
exec 9>"${XDG_RUNTIME_DIR:?}/qp-backlight-step.lock"
flock 9
snapshot=$(sh "$(dirname -- "$0")/read-backlight.sh" "$connector" "$device_override")
IFS=$(printf '\t') read -r device level maximum <<EOF
$snapshot
EOF
[ "$maximum" -gt 0 ] || exit 1

percentage=$(((level * 100 + maximum / 2) / maximum))
case "$direction" in
    up) target=$(((percentage / 5 + 1) * 5)) ;;
    down) target=$((((percentage + 4) / 5 - 1) * 5)) ;;
esac
target=$(((target * maximum + 50) / 100))
# Coarse devices may round the target back to the current hardware step.
case "$direction" in
    up) [ "$target" -gt "$level" ] || target=$((level + 1)) ;;
    down) [ "$target" -lt "$level" ] || target=$((level - 1)) ;;
esac
# The usual brightnessctl floor keeps a backlight from switching off.
[ "$target" -ge 1 ] || target=1
[ "$target" -le "$maximum" ] || target=$maximum
[ "$target" -ne "$level" ] || exit 0
exec brightnessctl --quiet --class=backlight --device="$device" set "$target"
