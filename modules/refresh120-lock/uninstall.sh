#!/system/bin/sh
BACKUP=/data/adb/refresh120_lock_backup.txt
FLAG=/data/adb/refresh120_lock_enabled
LOG=/data/adb/refresh120_lock.log
GAMES="com.tencent.ig com.pubg.imobile com.pubg.krmobile com.vng.pubgmobile com.rekoo.pubgm com.activision.callofduty.shooter com.garena.game.codm com.dts.freefireth com.dts.freefiremax com.mobile.legends com.mojang.minecraftpe com.supercell.clashroyale com.supercell.clashofclans com.riotgames.league.wildrift com.tencent.tmgp.sgame"

restore_key() {
  # $1 namespace, $2 key, $3 saved value
  if [ -n "$3" ] && [ "$3" != "null" ]; then
    settings put "$1" "$2" "$3"
  else
    settings delete "$1" "$2"
  fi
}

if [ -f "$BACKUP" ]; then
  . "$BACKUP"
  restore_key system peak_refresh_rate "$OLD_PEAK"
  restore_key system user_refresh_rate "$OLD_USER"
  restore_key system min_refresh_rate "$OLD_MIN"
  restore_key secure miui_refresh_rate "$OLD_SEC_MIUI"
  restore_key secure user_refresh_rate "$OLD_SEC_USER"
  rm -f "$BACKUP"
else
  settings delete system peak_refresh_rate
  settings delete system user_refresh_rate
  settings delete system min_refresh_rate
  settings delete secure miui_refresh_rate
  settings delete secure user_refresh_rate
fi

# Clean every footprint this module family ever wrote (v1 secure,
# v2.2 secure+global, v2.3 system, v2.4 system+secure).
settings delete secure peak_refresh_rate
settings delete secure min_refresh_rate
settings delete global peak_refresh_rate
settings delete global min_refresh_rate
settings delete global user_refresh_rate

# PowerKeeper keeps the last override until it restarts; send 60 so
# games return to normal even before the next reboot.
for _g in $GAMES; do
  am broadcast --user 0 -a com.xiaomi.joyose.OVERRIDE_GAME_FRESHRATE -p com.miui.powerkeeper --es override_pkg_name "$_g" --ei override_freshrate 60 >/dev/null 2>&1
done

rm -f "$FLAG" "$LOG"
