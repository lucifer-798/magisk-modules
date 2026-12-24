#!/system/bin/sh
# Late-start service: restore the ROM deviceLevelList (from HyperUnlocked's
# own pre-module backup), re-enable background blur in settings, and watch
# for drift or the disable flag.
MODDIR=${0%/*}
LOG=/data/adb/cc_style_restore.log
HU_BAK_FILE=/data/adb/HyperUnlocked/default_deviceLevelList.txt
. "$MODDIR/blur_props.sh"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }

restore_prefix() {
    # Return to the values saved at install time (pre-fix state).
    # Validate the saved deviceLevelList shape first: an installer-context
    # settings failure can leave non-value text in the backup file.
    SAVED_DLL="$(cat "$MODDIR/backup/deviceLevelList.txt" 2>/dev/null)"
    case "$SAVED_DLL" in
        v:*,c:*,g:*)
            settings put system deviceLevelList "$SAVED_DLL"
            ;;
        *)
            HU_BAK="$(cat "$HU_BAK_FILE" 2>/dev/null)"
            case "$HU_BAK" in
                v:*,c:*,g:*) settings put system deviceLevelList "$HU_BAK" ;;
                *) settings delete system deviceLevelList >/dev/null 2>&1 ;;
            esac
            SAVED_DLL="(invalid backup; used ROM backup)"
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
    log "restored pre-fix values (deviceLevelList=$SAVED_DLL advanced_visual_release=$SAVED_AVR background_blur_enable=$SAVED_BBE)"
}

apply_fix() {
    HU_BAK="$(cat "$HU_BAK_FILE" 2>/dev/null)"
    if [ -n "$HU_BAK" ]; then
        CUR="$(settings get system deviceLevelList)"
        if [ "$CUR" != "$HU_BAK" ]; then
            settings put system deviceLevelList "$HU_BAK"
            log "deviceLevelList restored: $CUR -> $HU_BAK"
        fi
    fi
    if blur_is_off; then
        apply_blur_on
        log "blur drifted off; blur-on props reapplied"
    fi
    if [ "$(settings get secure background_blur_enable)" = "0" ]; then
        settings put secure background_blur_enable 1
        log "background_blur_enable restored to 1"
    fi
}

# Wait for boot completion so the settings provider is ready.
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ $i -lt 60 ]; do
    sleep 2
    i=$((i + 1))
done

log "service start: deviceLevelList=$(settings get system deviceLevelList) advanced_visual_release=$(getprop persist.sys.advanced_visual_release) enable_blurs_on_windows=$(getprop enable_blurs_on_windows) background_blur_enable=$(settings get secure background_blur_enable)"
apply_fix

# Light watch: re-assert the fix if something rewrites it, and restore
# pre-fix values when the module is disabled.
while true; do
    if [ -f "$MODDIR/disable" ]; then
        restore_prefix
        log "module disabled; pre-fix values restored; service stops"
        exit 0
    fi
    apply_fix
    sleep 20
done
