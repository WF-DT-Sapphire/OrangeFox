#!/bin/bash
#
# OrangeFox sapphire community branding callback.
#
# Invoked by vendor/recovery/OrangeFox_vendor.sh through
# FOX_LOCAL_CALLBACK_SCRIPT (exported in device/xiaomi/sapphire/vendorsetup.sh):
#   --first-call <ramdisk> : install community credits in /twres/credits.txt
#                            and set the default theme to Black
#   --last-call  <zipdir>  : add CREDITS.txt to the ZIP before it is signed.
#
# The installer's TARGET_DEVICE="sapphire" / TARGET_DEVICE_ALS="sapphiren"
# come natively from the twrp_sapphire product (FOX_DEVICE=sapphire) and
# vendorsetup.sh (TARGET_DEVICE_ALT="sapphiren").
#
set -euo pipefail

TARGET_DIR="${1:-}"
MODE="${2:-}"

if [ -z "$TARGET_DIR" ] || [ -z "$MODE" ]; then
    echo "usage: $0 <directory> --first-call|--last-call" >&2
    exit 1
fi

DEVICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CREDITS="$DEVICE_DIR/prebuilt/credits.txt"
BLACK_STYLE="$DEVICE_DIR/prebuilt/themes/style.xml"

case "$MODE" in
    --first-call)
        if [ -d "$TARGET_DIR/twres" ]; then
            if [ -f "$CREDITS" ]; then
                cp -f "$CREDITS" "$TARGET_DIR/twres/credits.txt"
                echo "-- [sapphire] Installed community credits in /twres/credits.txt"
            else
                echo "-- [sapphire] WARNING: $CREDITS not found" >&2
            fi
            if [ -d "$TARGET_DIR/twres/themes" ] && [ -f "$BLACK_STYLE" ]; then
                cp -f "$BLACK_STYLE" "$TARGET_DIR/twres/themes/style.xml"
                echo "-- [sapphire] Default theme set to Black (/twres/themes/style.xml)"
            fi
        fi
        ;;
    --last-call)
        if [ -f "$CREDITS" ]; then
            cp -f "$CREDITS" "$TARGET_DIR/CREDITS.txt"
            echo "-- [sapphire] Added CREDITS.txt to the ZIP root"
        else
            echo "-- [sapphire] WARNING: $CREDITS not found" >&2
        fi
        ;;
    *)
        echo "unknown mode: $MODE" >&2
        exit 1
        ;;
esac
