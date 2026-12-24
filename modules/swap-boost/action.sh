#!/system/bin/sh
# Swap Boost v1.0 - status view (idempotent, safe to press anytime)
# Prints live values first, then reapplies the mechanism.

MODDIR=${0%/*}
SWAP_FILE=/data/adb/swap_boost/swapfile.img

echo "=== Swap Boost status ==="
echo "Device: $(getprop ro.product.device) / $(getprop ro.product.model)"
echo "RAM + swap:"
free -m 2>/dev/null | head -3
echo "Active swap areas (/proc/swaps):"
cat /proc/swaps 2>/dev/null
echo "swappiness: $(cat /proc/sys/vm/swappiness 2>/dev/null)"
echo "vfs_cache_pressure: $(cat /proc/sys/vm/vfs_cache_pressure 2>/dev/null)"
if [ -f "$SWAP_FILE" ]; then
  echo "Swap file: present ($(du -m "$SWAP_FILE" 2>/dev/null | awk '{print $1}') MB)"
else
  echo "Swap file: MISSING (reinstall module)"
fi
if [ -d /data/adb/modules/game_stability ] && [ ! -f /data/adb/modules/game_stability/disable ]; then
  echo "game_stability: active (ZRAM layer present)"
else
  echo "game_stability: not active"
fi
echo "--- reapplying ---"
echo 100 > /proc/sys/vm/swappiness 2>/dev/null
echo 50 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
if [ -f "$SWAP_FILE" ] && ! grep -q "swapfile.img" /proc/swaps 2>/dev/null; then
  swapon "$SWAP_FILE" -p 100 2>/dev/null && echo "swap file: turned ON" || echo "swap file: swapon FAILED"
else
  echo "swap file: already on"
fi
echo "Done. Screenshot this whole output and send it."
