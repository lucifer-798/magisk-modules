# Magisk Modules — POCO C75 (lake)

Magisk modules built and tested for the **POCO C75 4G** (codename `lake`, Helio G81, Mali-G52), running HyperOS. Each module backs up the values it touches and restores them on uninstall.

> ماژول‌های مجیسک برای POCO C75. هر ماژول قبل از تغییر، مقدار قبلی رو ذخیره می‌کنه و با حذف ماژول همه‌چیز برمی‌گرده به حالت اول.

## Modules

| Module | Version | What it does |
| --- | --- | --- |
| [refresh120-lock](modules/refresh120-lock) | v2.4 | Locks the panel at its real 120Hz: AOSP system keys + Xiaomi secure keys (`miui_refresh_rate`, `user_refresh_rate`) + PowerKeeper game override broadcast. No SurfaceFlinger/renderer props. Action button shows status and reapplies. |
| [game-stability](modules/game-stability) | v1.0 | Reduces game crashes: protects the game process from low-memory kills, enables ZRAM swap, larger GPU caches. No thermal disabling, no GPU overclock. |
| [swap-boost](modules/swap-boost) | v1.0 | Overflow swap file on internal storage for when RAM runs out. Sits behind ZRAM and only catches what ZRAM cannot hold. Clean removal deletes the file and restores prior values. |
| [cc-style-restore](modules/cc-style-restore) | v1.3 | Restores the glassy HyperOS 4 control center after HyperUnlocked downgraded the visual tier and left persist props behind. Finalizes the fix so the module can be uninstalled afterwards and the menu stays. |

## Install

1. Download the module zip from [Releases](../../releases) (or zip a module folder yourself: `module.prop` must be at the zip root).
2. Magisk app → Modules → Install from storage → pick the zip.
3. Reboot.
4. Use the module's **Action** button in Magisk to check status.

## Remove

Magisk app → Modules → Remove → reboot. Every module restores its backed-up values and deletes its own files.

## Notes / honesty

- The POCO C75 panel is hardware **120Hz** (240Hz is touch sampling). No module can make it display 240Hz.
- PUBG's stable ceiling on the Helio G81 is **60fps**. These modules reduce memory-kill/cache lag; they do not add fps and do not spoof the device model.
- Built for `lake` only. Other devices: read the scripts first, you are on your own.

## Donate ❤️

If a module helped you, a small donation keeps the work going:

- **USDT (TRC20 / Tron):** `TTG5U5aypCQ8y4UMqhmaXBeRTWw6jdw7Ui`
- **Litecoin (LTC):** `ltc1qmntqq3wjpmsah9prsq6w2efw94ymenh9gu9dz9`
- **Bitcoin (BTC):** `bc1qn5gshpql28c803pkvgy0wx8ddvd79gx5xhthzf`

⚠️ Send only on the matching network — wrong network = lost funds.
