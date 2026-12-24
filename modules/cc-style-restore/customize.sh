#!/system/bin/sh
# CC Style Restore v1.3 - finalize: bake the restored values in permanently.
# Runs inside Magisk installer: $MODPATH, ui_print, abort are available.
#
# What finalize means: the current good values (ROM visual tier + blur on)
# become the module's restore target. After this version is installed and
# the phone reboots once, uninstalling the module restores those same good
# values, so the control center stays fixed without the module.

ui_print "- CC Style Restore v1.3 (finalize)"
ui_print "- Baking the restored values in so the module can be removed afterwards"

DEVICE="$(getprop ro.product.device)"
if [ "$DEVICE" != "lake" ]; then
    abort "! This module was built for POCO C75 (lake). Your device: $DEVICE"
fi

. "$MODPATH/blur_props.sh"

# Make sure the good state is active right now, then record it as the
# permanent restore target.
resetprop --delete persist.sys.advanced_visual_release 2>/dev/null
if blur_is_off; then
    apply_blur_on
    ui_print "- Blur was off; blur-on values applied before finalizing."
fi

mkdir -p "$MODPATH/backup"

CUR_AVR="$(getprop persist.sys.advanced_visual_release)"
echo "$CUR_AVR" > "$MODPATH/backup/advanced_visual_release.txt"
ui_print "- Final advanced_visual_release: $CUR_AVR"

backup_blur_props "$MODPATH/backup/blur_props.txt"
ui_print "- Final blur values recorded."

CUR_DLL="$(settings get system deviceLevelList)"
case "$CUR_DLL" in
    v:*,c:*,g:*)
        echo "$CUR_DLL" > "$MODPATH/backup/deviceLevelList.txt"
        ui_print "- Final deviceLevelList: $CUR_DLL"
        ;;
    *)
        HU_BAK="$(cat /data/adb/HyperUnlocked/default_deviceLevelList.txt 2>/dev/null)"
        case "$HU_BAK" in
            v:*,c:*,g:*)
                echo "$HU_BAK" > "$MODPATH/backup/deviceLevelList.txt"
                ui_print "- Final deviceLevelList (ROM backup): $HU_BAK"
                ;;
            *)
                ui_print "! No valid deviceLevelList readable; restore will delete the key."
                echo "" > "$MODPATH/backup/deviceLevelList.txt"
                ;;
        esac
        ;;
esac

CUR_BBE="$(settings get secure background_blur_enable)"
case "$CUR_BBE" in
    0|1)
        echo "$CUR_BBE" > "$MODPATH/backup/background_blur_enable.txt"
        ;;
    *)
        echo "1" > "$MODPATH/backup/background_blur_enable.txt"
        ;;
esac
ui_print "- Final background_blur_enable: $(cat "$MODPATH/backup/background_blur_enable.txt")"

ui_print "- Done. Reboot once, check the control center,"
ui_print "- then uninstall this module; the menu will stay."
