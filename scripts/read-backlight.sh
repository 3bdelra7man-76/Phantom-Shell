#!/bin/sh
# Print one sysfs snapshot: device, actual level, and maximum.
connector=$1
device=$2
backlights=/sys/class/backlight
path=

if [ -n "$device" ]; then
    case "$device" in .|..|*/*) exit 1 ;; esac
    path=$backlights/$device
else
    [ -n "$connector" ] || exit 1
    # Use the connector's own backlight when exposed directly by DRM.
    for output in /sys/class/drm/card*-"$connector"; do
        for candidate in "$output"/*; do
            [ -r "$candidate/max_brightness" ] || continue
            path=$candidate
            break 2
        done
    done
    if [ -z "$path" ]; then
        # Firmware drivers can be independent of DRM. Use that fallback only
        # for an internal connector and an unambiguous kernel backlight.
        case "$connector" in eDP-*|LVDS-*|DSI-*) ;; *) exit 1 ;; esac
        set -- "$backlights"/*
        [ "$#" -eq 1 ] || exit 1
        path=$1
    fi
fi

IFS= read -r maximum < "$path/max_brightness" || exit 1
if [ -r "$path/actual_brightness" ]; then
    IFS= read -r level < "$path/actual_brightness" || exit 1
else
    IFS= read -r level < "$path/brightness" || exit 1
fi
printf '%s\t%s\t%s\n' "${path##*/}" "$level" "$maximum"
