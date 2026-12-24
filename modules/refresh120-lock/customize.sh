#!/system/bin/sh
DEVICE=$(getprop ro.product.device)
ui_print "****************************************"
ui_print " 120Hz Lock Clean v2.4 - POCO C75"
ui_print " AOSP + Xiaomi secure refresh keys"
ui_print " + PowerKeeper game override."
ui_print " No SF/renderer props."
ui_print "****************************************"
case "$DEVICE" in
  lake) ui_print " Device check OK: $DEVICE" ;;
  *) ui_print " WARNING: device is $DEVICE, built for lake (POCO C75)" ;;
esac
if [ -d /data/adb/modules/refresh240_spoof ] && [ ! -f /data/adb/modules/refresh240_spoof/disable ] && [ ! -f /data/adb/modules/refresh240_spoof/remove ]; then
  ui_print " !!! OLD v1 MODULE STILL ACTIVE !!!"
  ui_print " Remove 240Hz Refresh Spoof and reboot"
  ui_print " first, or PUBG may keep crashing."
fi
mkdir -p /data/adb 2>/dev/null
touch /data/adb/refresh120_lock_enabled 2>/dev/null
set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/action.sh 0 0 0755
set_perm $MODPATH/uninstall.sh 0 0 0755
ui_print " After reboot: Settings > Display >"
ui_print " Refresh rate > Custom > 120Hz"
ui_print " Action button = status + reapply"
ui_print " (it never turns the lock off)"
