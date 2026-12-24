#!/system/bin/sh
# Swap Boost v1.0 - install-time setup
# Creates the swap file on internal storage and records prior values.
# The file is deleted again by uninstall.sh.

SWAP_DIR=/data/adb/swap_boost
SWAP_FILE=$SWAP_DIR/swapfile.img

ui_print "****************************************"
ui_print " Swap Boost v1.0 (POCO C75)"
ui_print " Overflow swap on internal storage,"
ui_print " behind ZRAM. Clean removal included."
ui_print "****************************************"

# --- Device guard: built for POCO C75 (lake) only ---
DEVICE=$(getprop ro.product.device)
[ -z "$DEVICE" ] && DEVICE=$(getprop ro.build.product)
if [ "$DEVICE" != "lake" ]; then
  abort "Swap Boost is built for POCO C75 (lake). This device reports: $DEVICE"
fi
ui_print "- Device check passed (lake)"

# --- Record prior values before touching anything ---
# Keep an existing backup on update so restore returns to pre-module values.
if [ ! -f "$MODPATH/backup_swappiness" ]; then
  cat /proc/sys/vm/swappiness > "$MODPATH/backup_swappiness" 2>/dev/null
fi
if [ ! -f "$MODPATH/backup_vfs_cache_pressure" ]; then
  cat /proc/sys/vm/vfs_cache_pressure > "$MODPATH/backup_vfs_cache_pressure" 2>/dev/null
fi

# --- Pick swap size from free space on /data (KB) ---
FREE_KB=$(df /data 2>/dev/null | awk 'NR==2 {print $4}')
case "$FREE_KB" in ''|*[!0-9]*) FREE_KB=0 ;; esac
if [ "$FREE_KB" -ge 6291456 ]; then
  SIZE_MB=4096
elif [ "$FREE_KB" -ge 3145728 ]; then
  SIZE_MB=2048
else
  abort "Not enough free space on internal storage for a swap file (need at least 3 GB free)."
fi
ui_print "- Free space OK, swap size: ${SIZE_MB} MB"

# --- Create the swap file (real blocks via dd; fallocate holes break swap) ---
mkdir -p "$SWAP_DIR"
if [ -f "$SWAP_FILE" ]; then
  swapoff "$SWAP_FILE" 2>/dev/null
  rm -f "$SWAP_FILE"
fi
ui_print "- Creating swap file, this can take a minute..."
dd if=/dev/zero of="$SWAP_FILE" bs=1048576 count=$SIZE_MB 2>/dev/null
if [ ! -f "$SWAP_FILE" ]; then
  abort "Swap file creation failed."
fi
chmod 600 "$SWAP_FILE"
mkswap "$SWAP_FILE" >/dev/null 2>&1
echo "$SIZE_MB" > "$MODPATH/swap_size_mb"
ui_print "- Swap file ready. Reboot to activate."

set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/action.sh 0 0 0755
set_perm $MODPATH/uninstall.sh 0 0 0755
