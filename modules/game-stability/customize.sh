#!/system/bin/sh
ui_print "****************************************"
ui_print " Game Stability - Anti Crash v1.0"
ui_print " Protects games from memory kills,"
ui_print " enables ZRAM, larger GPU caches."
ui_print " No thermal or GPU overclock tricks."
ui_print "****************************************"
set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/action.sh 0 0 0755
set_perm $MODPATH/uninstall.sh 0 0 0755
