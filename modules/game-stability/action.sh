#!/system/bin/sh
FLAG=/data/adb/game_stability_enabled
if [ -f "$FLAG" ]; then
  rm -f "$FLAG"
  echo 60 > /proc/sys/vm/swappiness 2>/dev/null
  echo "Game Stability OFF (swappiness restored; reboot clears the rest)"
else
  touch "$FLAG"
  echo 100 > /proc/sys/vm/swappiness 2>/dev/null
  echo "Game Stability ON"
fi
