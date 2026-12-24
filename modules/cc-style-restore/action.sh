#!/system/bin/sh
# Status view: prints values as they stand first, then reapplies the fix.
# Safe to press any time; it never turns the fix off.
MODDIR=${0%/*}
HU_BAK_FILE=/data/adb/HyperUnlocked/default_deviceLevelList.txt
. "$MODDIR/blur_props.sh"

echo "== CC Style Restore v1.3 (finalize) status =="
echo "deviceLevelList now:         $(settings get system deviceLevelList)"
echo "advanced_visual_release now: $(getprop persist.sys.advanced_visual_release)"
echo "ROM deviceLevelList backup:  $(cat "$HU_BAK_FILE" 2>/dev/null)"
echo "blur signature off:          $(blur_is_off && echo YES || echo no)"
echo "enable_blurs_on_windows:     $(getprop enable_blurs_on_windows)"
echo "background_blur_supported:   $(getprop persist.sys.background_blur_supported)"
echo "sf.disable_blurs:            $(getprop persist.sys.sf.disable_blurs)"
echo "ro.miui.has_blur:            $(getprop ro.miui.has_blur)"
echo "background_blur_enable:      $(settings get secure background_blur_enable)"
echo "pre-fix backup: deviceLevelList=$(cat "$MODDIR/backup/deviceLevelList.txt" 2>/dev/null) advanced_visual_release=$(cat "$MODDIR/backup/advanced_visual_release.txt" 2>/dev/null) background_blur_enable=$(cat "$MODDIR/backup/background_blur_enable.txt" 2>/dev/null)"

echo
echo "== HyperUnlocked XML changes (control/style/blur/qs lines) =="
HU_XML="$(find /data/adb/modules/HyperUnlocked -path '*device_features/lake.xml' 2>/dev/null | head -n 1)"
ROM_XML=/data/adb/HyperUnlocked/bakxml/lake.xml
if [ -n "$HU_XML" ] && [ -f "$ROM_XML" ]; then
    echo "edited: $HU_XML"
    echo "original: $ROM_XML"
    grep -iE 'control|cc_|style|blur|qs_|shade|panel' "$ROM_XML" | sed 's/^/ROM  /'
    grep -iE 'control|cc_|style|blur|qs_|shade|panel' "$HU_XML" | sed 's/^/HU   /'
else
    echo "(lake.xml pair not found: HU_XML=$HU_XML ROM_XML exists=$([ -f "$ROM_XML" ] && echo yes || echo no))"
fi

echo
echo "log tail:"
tail -n 6 /data/adb/cc_style_restore.log 2>/dev/null

echo
echo "== Reapplying fix =="
resetprop --delete persist.sys.advanced_visual_release 2>/dev/null
HU_BAK="$(cat "$HU_BAK_FILE" 2>/dev/null)"
if [ -n "$HU_BAK" ]; then
    settings put system deviceLevelList "$HU_BAK"
    echo "deviceLevelList set to ROM value: $HU_BAK"
fi
if blur_is_off; then
    apply_blur_on
    echo "blur-on props applied"
fi
if [ "$(settings get secure background_blur_enable)" = "0" ]; then
    settings put secure background_blur_enable 1
    echo "background_blur_enable set to 1"
fi
echo "advanced_visual_release after delete: $(getprop persist.sys.advanced_visual_release)"
echo "enable_blurs_on_windows after fix:    $(getprop enable_blurs_on_windows)"
echo
echo "Reboot once so SystemUI reads the restored values,"
echo "then pull down the control center and screenshot it."
echo "After that reboot the fix is permanent: uninstalling"
echo "this module restores these same good values."
