#!/system/bin/sh
# Status + reapply. This button never turns the lock off; turning it
# off is done by disabling the module in Magisk (the service then
# restores the original values) or by uninstalling it.
FLAG=/data/adb/refresh120_lock_enabled
LOG=/data/adb/refresh120_lock.log
GAMES="com.tencent.ig com.pubg.imobile com.pubg.krmobile com.vng.pubgmobile com.rekoo.pubgm com.activision.callofduty.shooter com.garena.game.codm com.dts.freefireth com.dts.freefiremax com.mobile.legends com.mojang.minecraftpe com.supercell.clashroyale com.supercell.clashofclans com.riotgames.league.wildrift com.tencent.tmgp.sgame"

override_pkg() {
  am broadcast --user 0 -a com.xiaomi.joyose.OVERRIDE_GAME_FRESHRATE -p com.miui.powerkeeper --es override_pkg_name "$1" --ei override_freshrate 120 >/dev/null 2>&1
}

echo "=== 120Hz Lock v2.4 status ==="
if [ -f "$FLAG" ]; then echo "lock flag: ON"; else echo "lock flag: OFF (service will not apply)"; fi
echo "system peak=$(settings get system peak_refresh_rate) min=$(settings get system min_refresh_rate) user=$(settings get system user_refresh_rate)"
echo "secure miui=$(settings get secure miui_refresh_rate) user=$(settings get secure user_refresh_rate)"
if [ -d /data/adb/modules/refresh240_spoof ] && [ ! -f /data/adb/modules/refresh240_spoof/disable ]; then
  echo "WARNING: old v1 module still installed - remove it + reboot (crash suspect)"
else
  echo "old v1 module: not active"
fi
_r=$(getprop debug.hwui.renderer)
if [ -n "$_r" ]; then echo "WARNING renderer prop active: $_r"; else echo "renderer prop: clean"; fi
echo "--- display render rate (dumpsys) ---"
dumpsys display 2>/dev/null | grep -m 4 -E 'mActiveRenderFrameRate|mDisplayModeSpecs|mPrivGames|fpsconfig'
echo "--- last log lines ---"
tail -n 12 "$LOG" 2>/dev/null
echo "--- reapplying lock now ---"
touch "$FLAG"
settings put system peak_refresh_rate 120.0
settings put system min_refresh_rate 120.0
settings put system user_refresh_rate 120
settings put secure miui_refresh_rate 120
settings put secure user_refresh_rate 120
for _g in $GAMES; do
  if pm path "$_g" >/dev/null 2>&1; then override_pkg "$_g"; echo "override 120 -> $_g"; fi
done
echo "system peak=$(settings get system peak_refresh_rate) min=$(settings get system min_refresh_rate) user=$(settings get system user_refresh_rate)"
echo "secure miui=$(settings get secure miui_refresh_rate) user=$(settings get secure user_refresh_rate)"
echo "Done. Screenshot this output for diagnosis."
