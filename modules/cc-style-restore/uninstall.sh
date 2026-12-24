#!/system/bin/sh
# Restore every value this module touched, from the install-time backup.
MODDIR=${0%/*}
[ -d "$MODDIR/backup" ] || MODDIR=/data/adb/modules/cc_style_restore
. "$MODDIR/blur_props.sh"

SAVED_DLL="$(cat "$MODDIR/backup/deviceLevelList.txt" 2>/dev/null)"
case "$SAVED_DLL" in
    v:*,c:*,g:*)
        settings put system deviceLevelList "$SAVED_DLL"
        ;;
    *)
        HU_BAK="$(cat /data/adb/HyperUnlocked/default_deviceLevelList.txt 2>/dev/null)"
        case "$HU_BAK" in
            v:*,c:*,g:*) settings put system deviceLevelList "$HU_BAK" ;;
            *) settings delete system deviceLevelList >/dev/null 2>&1 ;;
        esac
        ;;
esac

SAVED_AVR="$(cat "$MODDIR/backup/advanced_visual_release.txt" 2>/dev/null)"
if [ -n "$SAVED_AVR" ]; then
    resetprop -n -p persist.sys.advanced_visual_release "$SAVED_AVR"
else
    resetprop --delete persist.sys.advanced_visual_release 2>/dev/null
fi

restore_blur_props "$MODDIR/backup/blur_props.txt"

SAVED_BBE="$(cat "$MODDIR/backup/background_blur_enable.txt" 2>/dev/null)"
if [ -n "$SAVED_BBE" ] && [ "$SAVED_BBE" != "null" ]; then
    settings put secure background_blur_enable "$SAVED_BBE"
else
    settings delete secure background_blur_enable >/dev/null 2>&1
fi

rm -f /data/adb/cc_style_restore.log
exit 0
