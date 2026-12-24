#!/system/bin/sh
# Runs before zygote/SystemUI start:
# 1. Remove the persist override so the ROM's own advanced_visual_release
#    default applies to this boot.
# 2. If blur is off (HyperUnlocked bluroff signature), restore blur-on
#    prop values so SystemUI can use the glassy control center.
MODDIR=${0%/*}
LOG=/data/adb/cc_style_restore.log
. "$MODDIR/blur_props.sh"

resetprop --delete persist.sys.advanced_visual_release 2>/dev/null
echo "$(date '+%Y-%m-%d %H:%M:%S') post-fs-data: override removed, advanced_visual_release=$(getprop persist.sys.advanced_visual_release)" >> "$LOG"

if blur_is_off; then
    apply_blur_on
    echo "$(date '+%Y-%m-%d %H:%M:%S') post-fs-data: blur was off, blur-on props applied (enable_blurs_on_windows=$(getprop enable_blurs_on_windows))" >> "$LOG"
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') post-fs-data: blur already on, props untouched" >> "$LOG"
fi
