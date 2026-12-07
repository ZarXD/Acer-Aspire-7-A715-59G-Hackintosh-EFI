# SMCBatteryManager ACPI Notify 0x81 Fix (VirtualSMC 1.3.9)

Fixes a ~2,000 Hz `AppleSmartBatteryManager` notification storm (`kernel_task` 100–135% CPU, idle temps 76–94°C, audio stutter) on Acer Aspire 7 A715-59G (Clevo ODM) whenever the battery fuel gauge recalibrates `EC.BFC0` (Full Charge Capacity) at 100% charge.

## Root Cause
In the OEM DSDT (`_SB.BAT0.UPBS`, called by `_BST`):
```asl
If ((BFCC != ^^PC00.LPCB.EC.BFC0))
{
    Notify (BAT0, 0x81) // Information Change
}
```
Stock `SMCBatteryManager` ignored the `0x81` notification code in `BatteryManager::acpiNotification()` and skipped re-evaluating `_BIX`/`_BIF` while the battery was already connected and full. Every subsequent `_BST` call re-emitted `Notify (BAT0, 0x81)` in an infinite kernel loop.

## Fix
- Inspects `kIOACPIMessageDeviceNotification` argument safely (both pointer `argSize >= sizeof(UInt32)` and value `argSize == 0` forms).
- When `notifyCode == 0x81` (ACPI Spec §10.2.2 Battery Information Changed), sets `needUpdate = true` for the matching battery so `checkDevices()` refreshes `_BIX`/`_BIF`, syncing `BFCC = EC.BFC0` and updating macOS `MaxCapacity` immediately.

## Rebuild
```bash
./build.sh
```
