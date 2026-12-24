#!/system/bin/sh
# Shared blur prop table: name=value pairs for the blur-on state, taken from
# HyperUnlocked's own bluron group so the fix matches what the module itself
# would set with blur enabled.
BLUR_ON_PROPS="
persist.sys.mi_shadow_supported=true
persist.sys.support_window_mishadow=true
persist.sys.support_view_mishadow=true
persist.sys.support_view_smoothcorner=true
persist.sys.support_window_smoothcorner=true
ro.miui.backdrop_sampling_enabled=true
enable_blurs_on_windows=1
persist.sys.add_blurnoise_supported=true
persist.sys.background_blur_status_default=true
persist.sys.background_blur_supported=true
persist.sys.sf.disable_blurs=false
ro.launcher.blur.appLaunch=1
ro.miui.has_blur=1
ro.miui.has_real_blur=1
ro.sf.blurs_are_caro=0
sf.blurs_are_expensive=0
ro.sf.blurs_are_expensive=0
ro.surface_flinger.supports_background_blur=1
persist.sys.background_blur_setting=1
persist.sys.launcher_blur_supported=true
"

# Blur is considered off when any of these signature values is present.
blur_is_off() {
    [ "$(getprop enable_blurs_on_windows)" = "0" ] && return 0
    [ "$(getprop persist.sys.background_blur_supported)" = "false" ] && return 0
    [ "$(getprop persist.sys.sf.disable_blurs)" = "true" ] && return 0
    [ "$(getprop ro.miui.has_blur)" = "0" ] && return 0
    return 1
}

apply_blur_on() {
    for pair in $BLUR_ON_PROPS; do
        name="${pair%%=*}"
        value="${pair#*=}"
        case "$name" in
            persist.*) resetprop -n -p "$name" "$value" ;;
            *) resetprop -n "$name" "$value" ;;
        esac
    done
}

backup_blur_props() {
    # $1 = backup file. Saves name=value for every blur prop (empty = unset).
    : > "$1"
    for pair in $BLUR_ON_PROPS; do
        name="${pair%%=*}"
        echo "$name=$(getprop "$name")" >> "$1"
    done
}

restore_blur_props() {
    # $1 = backup file written by backup_blur_props.
    [ -f "$1" ] || return 0
    while IFS='=' read -r name value; do
        [ -n "$name" ] || continue
        if [ -n "$value" ]; then
            case "$name" in
                persist.*) resetprop -n -p "$name" "$value" ;;
                *) resetprop -n "$name" "$value" ;;
            esac
        else
            resetprop --delete "$name" 2>/dev/null
        fi
    done < "$1"
}
