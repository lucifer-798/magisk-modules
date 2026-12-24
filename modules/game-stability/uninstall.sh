#!/system/bin/sh
echo 60 > /proc/sys/vm/swappiness 2>/dev/null
echo 100 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
rm -f /data/adb/game_stability_enabled
