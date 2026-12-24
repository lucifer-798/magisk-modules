#!/system/bin/sh
MODDIR=${0%/*}
BACKUP=/data/adb/refresh120_lock_backup.txt
FLAG=/data/adb/refresh120_lock_enabled
LOG=/data/adb/refresh120_lock.log
GAMES="com.tencent.ig com.pubg.imobile com.pubg.krmobile com.vng.pubgmobile com.rekoo.pubgm com.activision.callofduty.shooter com.garena.game.codm com.dts.freefireth com.dts.freefiremax com.mobile.legends com.mojang.minecraftpe com.supercell.clashroyale com.supercell.clashofclans com.riotgames.league.wildrift com.tencent.tmgp.sgame"

log() {
  echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null
}

apply_settings() {
  # AOSP keys (floats) + Xiaomi secure keys (ints). HyperOS reads the
  # secure vendor keys for its own refresh selection; v2.3 missed
  # them and even deleted secure user_refresh_rate at boot.
  settings put system peak_refresh_rate 120.0
  settings put system min_refresh_rate 120.0
  settings put system user_refresh_rate 120
  settings put secure miui_refresh_rate 120
  settings put secure user_refresh_rate 120
}

readback() {
  echo "sys_peak=$(settings get system peak_refresh_rate) sys_min=$(settings get system min_refresh_rate) sys_user=$(settings get system user_refresh_rate) sec_miui=$(settings get secure miui_refresh_rate) sec_user=$(settings get secure user_refresh_rate)"
}

override_pkg() {
  am broadcast --user 0 -a com.xiaomi.joyose.OVERRIDE_GAME_FRESHRATE -p com.miui.powerkeeper --es override_pkg_name "$1" --ei override_freshrate 120 >/dev/null 2>&1
}

foreground_pkg() {
  _fg=$(dumpsys window windows 2>/dev/null | grep -m 1 -E 'mCurrentFocus|mFocusedApp' | sed -n 's/.*u[0-9]* \([a-zA-Z0-9_.]*\)\/.*/\1/p')
  if [ -z "$_fg" ]; then
    _fg=$(dumpsys activity activities 2>/dev/null | grep -m 1 'topResumedActivity' | sed -n 's/.*u[0-9]* \([a-zA-Z0-9_.]*\)\/.*/\1/p')
  fi
  echo "$_fg"
}

restore_all() {
  if [ -f "$BACKUP" ]; then
    . "$BACKUP"
    if [ -n "$OLD_PEAK" ] && [ "$OLD_PEAK" != "null" ]; then settings put system peak_refresh_rate "$OLD_PEAK"; else settings delete system peak_refresh_rate; fi
    if [ -n "$OLD_USER" ] && [ "$OLD_USER" != "null" ]; then settings put system user_refresh_rate "$OLD_USER"; else settings delete system user_refresh_rate; fi
    if [ -n "$OLD_MIN" ] && [ "$OLD_MIN" != "null" ]; then settings put system min_refresh_rate "$OLD_MIN"; else settings delete system min_refresh_rate; fi
    if [ -n "$OLD_SEC_MIUI" ] && [ "$OLD_SEC_MIUI" != "null" ]; then settings put secure miui_refresh_rate "$OLD_SEC_MIUI"; else settings delete secure miui_refresh_rate; fi
    if [ -n "$OLD_SEC_USER" ] && [ "$OLD_SEC_USER" != "null" ]; then settings put secure user_refresh_rate "$OLD_SEC_USER"; else settings delete secure user_refresh_rate; fi
  else
    settings delete system peak_refresh_rate
    settings delete system user_refresh_rate
    settings delete system min_refresh_rate
    settings delete secure miui_refresh_rate
    settings delete secure user_refresh_rate
  fi
  for _g in $GAMES; do
    am broadcast --user 0 -a com.xiaomi.joyose.OVERRIDE_GAME_FRESHRATE -p com.miui.powerkeeper --es override_pkg_name "$_g" --ei override_freshrate 60 >/dev/null 2>&1
  done
}

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 5

if [ -f "$LOG" ]; then
  _sz=$(wc -c < "$LOG" 2>/dev/null)
  if [ -n "$_sz" ] && [ "$_sz" -gt 65536 ]; then : > "$LOG"; fi
fi
log "v2.4 boot"

if [ -d /data/adb/modules/refresh240_spoof ] && [ ! -f /data/adb/modules/refresh240_spoof/disable ] && [ ! -f /data/adb/modules/refresh240_spoof/remove ]; then
  log "WARN old v1 module refresh240_spoof still active - its graphics props can crash games. Remove it and reboot."
fi
_r=$(getprop debug.hwui.renderer)
if [ -n "$_r" ]; then log "WARN debug.hwui.renderer=$_r (v1 prop still active until v1 removed + reboot)"; fi
_l=$(getprop debug.sf.latch_unsignaled)
if [ -n "$_l" ]; then log "WARN debug.sf.latch_unsignaled=$_l"; fi

# Backup once, covering every key this version writes. An existing
# v2.3 backup keeps its system values; only the missing secure keys
# are appended, from the values present right now.
if [ ! -f "$BACKUP" ]; then
  _p=$(settings get system peak_refresh_rate)
  _u=$(settings get system user_refresh_rate)
  _m=$(settings get system min_refresh_rate)
  if [ "$_p" = "120.0" ] && [ "$_m" = "120.0" ]; then
    _p=null
    _u=null
    _m=null
  fi
  {
    echo "OLD_PEAK=$_p"
    echo "OLD_USER=$_u"
    echo "OLD_MIN=$_m"
    echo "OLD_SEC_MIUI=$(settings get secure miui_refresh_rate)"
    echo "OLD_SEC_USER=$(settings get secure user_refresh_rate)"
  } > "$BACKUP"
  log "backup saved peak=$_p user=$_u min=$_m sec_miui=$(settings get secure miui_refresh_rate) sec_user=$(settings get secure user_refresh_rate)"
else
  if ! grep -q '^OLD_SEC_MIUI=' "$BACKUP" 2>/dev/null; then
    echo "OLD_SEC_MIUI=$(settings get secure miui_refresh_rate)" >> "$BACKUP"
    log "backup extended with secure miui key"
  fi
  if ! grep -q '^OLD_SEC_USER=' "$BACKUP" 2>/dev/null; then
    echo "OLD_SEC_USER=$(settings get secure user_refresh_rate)" >> "$BACKUP"
    log "backup extended with secure user key"
  fi
fi
touch "$FLAG"

# Global-namespace traces from v1/v2.2 only; secure keys are written
# by this version, never deleted here.
settings delete global peak_refresh_rate >/dev/null 2>&1
settings delete global min_refresh_rate >/dev/null 2>&1
settings delete global user_refresh_rate >/dev/null 2>&1

INSTALLED=""
for _g in $GAMES; do
  if pm path "$_g" >/dev/null 2>&1; then INSTALLED="$INSTALLED $_g"; fi
done
log "installed games:$INSTALLED"

LAST_FG=""
CYCLE=0
while true; do
  if [ -f "$MODDIR/disable" ]; then
    log "module disabled - restoring originals"
    restore_all
    rm -f "$FLAG"
    exit 0
  fi
  if [ -f "$FLAG" ]; then
    apply_settings
    for _g in $INSTALLED; do override_pkg "$_g"; done
    _fg=$(foreground_pkg)
    case "$_fg" in
      ""|com.miui.home|com.android.systemui|com.miui.powerkeeper|com.xiaomi.joyose|com.topjohnwu.magisk|com.android.settings)
        ;;
      *)
        override_pkg "$_fg"
        if [ "$_fg" != "$LAST_FG" ]; then
          log "foreground=$_fg override 120 sent"
          LAST_FG="$_fg"
        fi
        ;;
    esac
    CYCLE=$((CYCLE + 1))
    if [ "$CYCLE" -ge 20 ]; then
      CYCLE=0
      log "heartbeat $(readback) fg=$LAST_FG"
    fi
  fi
  sleep 15
done
