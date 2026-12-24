#!/system/bin/sh
# Swap Boost v1.0 - boot service
# Activates the internal-storage swap file as overflow behind ZRAM
# (low priority, so ZRAM is always used first) and watches the
# disable flag so disabling restores the same state as uninstalling.

MODDIR=${0%/*}
SWAP_DIR=/data/adb/swap_boost
SWAP_FILE=$SWAP_DIR/swapfile.img
LOG=/data/adb/swap_boost.log

log() { echo "$(date '+%m-%d %H:%M:%S') $1" >> "$LOG" 2>/dev/null; }

restore_values() {
  swapoff "$SWAP_FILE" 2>/dev/null
  # Only restore swappiness when game_stability is not managing it.
  if [ ! -d /data/adb/modules/game_stability ] || [ -f /data/adb/modules/game_stability/disable ]; then
    [ -f "$MODDIR/backup_swappiness" ] && cat "$MODDIR/backup_swappiness" > /proc/sys/vm/swappiness 2>/dev/null
    [ -f "$MODDIR/backup_vfs_cache_pressure" ] && cat "$MODDIR/backup_vfs_cache_pressure" > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
  fi
}

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 5

if [ -f "$MODDIR/disable" ]; then
  restore_values
  log "module disabled at boot, values restored"
  exit 0
fi

# Memory tuning: swap idle pages out instead of killing apps.
# If game_stability is active it already sets swappiness=100; same value, no fight.
echo 100 > /proc/sys/vm/swappiness 2>/dev/null
echo 50 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
echo 0 > /proc/sys/vm/page-cluster 2>/dev/null

# Activate overflow swap (priority 100: ZRAM at 32758 always wins)
if [ -f "$SWAP_FILE" ]; then
  if ! grep -q "swapfile.img" /proc/swaps 2>/dev/null; then
    if swapon "$SWAP_FILE" -p 100 2>/dev/null; then
      log "swap file active (overflow, priority 100)"
    else
      log "swapon FAILED - filesystem may reject swap files; send action output"
    fi
  fi
else
  log "swap file missing - reinstall the module to recreate it"
fi

# Watchdog: disable flag restores values; dropped swap is re-enabled.
while true; do
  if [ -f "$MODDIR/disable" ]; then
    restore_values
    log "module disabled, swap off and values restored"
    exit 0
  fi
  if [ -f "$SWAP_FILE" ] && ! grep -q "swapfile.img" /proc/swaps 2>/dev/null; then
    swapon "$SWAP_FILE" -p 100 2>/dev/null && log "swap file re-enabled"
  fi
  sleep 30
done
