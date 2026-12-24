#!/system/bin/sh
# Swap Boost v1.0 - clean removal
# Swap off, delete the swap file and its folder, restore prior values.

MODDIR=${0%/*}
SWAP_DIR=/data/adb/swap_boost
SWAP_FILE=$SWAP_DIR/swapfile.img

swapoff "$SWAP_FILE" 2>/dev/null
rm -rf "$SWAP_DIR"
rm -f /data/adb/swap_boost.log

# Restore prior values unless game_stability is managing them.
if [ ! -d /data/adb/modules/game_stability ] || [ -f /data/adb/modules/game_stability/disable ]; then
  [ -f "$MODDIR/backup_swappiness" ] && cat "$MODDIR/backup_swappiness" > /proc/sys/vm/swappiness 2>/dev/null
  [ -f "$MODDIR/backup_vfs_cache_pressure" ] && cat "$MODDIR/backup_vfs_cache_pressure" > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
fi
