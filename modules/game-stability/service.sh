#!/system/bin/sh
FLAG=/data/adb/game_stability_enabled
GAMES="com.tencent.ig com.pubg.imobile com.tencent.tmgp.pubgmhd com.dts.freefireth com.dts.freefiremax com.activision.callofduty.shooter com.mobile.legends com.miHoYo.GenshinImpact com.riotgames.league.wildrift"
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 5
[ -f "$FLAG" ] || touch "$FLAG"
# Memory: prefer swapping idle pages to ZRAM over killing apps
echo 100 > /proc/sys/vm/swappiness 2>/dev/null
echo 50 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
# Enable ZRAM swap if the device exposes it and it is not active
if [ -e /dev/block/zram0 ]; then
  if ! grep -q zram0 /proc/swaps 2>/dev/null; then
    echo 1 > /sys/block/zram0/reset 2>/dev/null
    echo 3221225472 > /sys/block/zram0/disksize 2>/dev/null
    mkswap /dev/block/zram0 2>/dev/null
    swapon /dev/block/zram0 -p 32758 2>/dev/null
  fi
fi
# Protect running games from the low-memory killer
while true; do
  if [ -f "$FLAG" ]; then
    for pkg in $GAMES; do
      pid=$(pidof "$pkg" 2>/dev/null)
      if [ -n "$pid" ]; then
        echo -800 > /proc/$pid/oom_score_adj 2>/dev/null
        renice -5 $pid 2>/dev/null
      fi
    done
  fi
  sleep 20
done
