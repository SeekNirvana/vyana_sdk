# Integration Guide

How to use Vyana SDK 3.0 in a Flutter app, for PRANA and SVARA rings. The [README](../README.md) has a short example for each task.

## Add the SDK

```yaml
dependencies:
  vyana_sdk:
    git:
      url: https://github.com/SeekNirvana/vyana_sdk.git
      ref: v3.2.0
```

Import `package:vyana_sdk/vyana_sdk.dart`. The package `vyana_svara` inside this repository is added by itself; do not import it.

For work on the SDK, point the app at a local copy instead, and switch back before a release build:

```yaml
dependencies:
  vyana_sdk:
    path: ../vyana_sdk
```

## Android

- `minSdk` 26, `compileSdk` 36, Kotlin 2.2 or newer.
- SVARA's library has ARM code only. On an x86_64 emulator the app builds, but SVARA audio does not work.
- Ask for `BLUETOOTH_SCAN` and `BLUETOOTH_CONNECT` on Android 12 and later, and for location on older versions, before scanning.
- SVARA may ask to be paired in system Bluetooth after it connects. Listen to `RingManager().pairingPrompts` and explain the prompt.
- SVARA's vendor library would limit your app's `ACCESS_FINE_LOCATION` to Android 11 and older. This SDK removes that limit, so location keeps working for apps that use it.
- If you turn on R8 code shrinking, it reports missing classes that PRANA's libraries mention but do not include. Add the `-dontwarn` rules that the build writes to `build/app/outputs/mapping/release/missing_rules.txt`.

## iOS

- iOS 15.0 or newer. Build for a real iPhone: the PRANA libraries have no simulator version.
- Add `NSBluetoothAlwaysUsageDescription` to `Info.plist`. Ring audio needs no microphone permission.
- Run `pod install` after updating this SDK. New native files are not found without it.
- For rings whose features the SVARA vendor's library gets wrong, the SDK opens a second CoreBluetooth connection to the same ring. It needs no other permission, and closes with the first.
- An app cannot remove a ring from the iPhone's Bluetooth settings. `unpair()` tells you when the user has to do it. It cannot tell a ring in the settings from one that another app keeps connected, so mention both.

## Upgrade from 0.2

1. Replace `VyanaSdk()` with `RingManager()`. The method names, arguments and results are the same.
2. Replace `initPlugin` with `initialize(savedRing: ...)`.
3. Save the ring's kind: `SavedRing.toJson()` includes it as `ringKind`. Rings saved without it are read as PRANA.
4. Use `reconnect(savedRing)` at launch. For PRANA it connects without a scan. If it answers `false` for a PRANA ring, scan and connect as before.
5. Replace disconnect plus `resetBond` with `unpair()`. If `manualStepNeeded` is true, ask the user to forget the ring in Bluetooth settings. If `unpaired` is false, offer `forget()`.
6. Decide what to show from `RingManager().capabilities`, not from the ring's name.

`VyanaSdk` still works on its own for apps that support PRANA only. It must not be used while a SVARA ring is paired.

## Data from SVARA

It arrives in the types PRANA's data already has.

- **Steps**: the ring sends running totals. The SDK turns them into amounts per record; a day's records add up to the ring's total. Replace a day's records at each sync, never merge two syncs. A ring without step history (`capabilities.steps` true, step history `unavailable`) gives only today's total, through `realTimeDataUpload`.
- **HRV**: milliseconds (RMSSD) on both platforms. For the ring in the changelog's 3.1.0 entry the scale is unconfirmed, so its values can be wrong by a constant factor. Say so if you show them, and do not work out stress from them.
- **Stress**: `CombinedDataDataInfo.stress` is the index the ring works out itself, 1 to 100, exactly as stored. Null means that the ring stored none. A record can have stress and no blood oxygen or HRV, which are then 0. `capabilities.stress` is about starting a reading, not about this history.
- **Sleep**: `sleepType` 0 means the ring did not know the stage. Show it as unknown. A short period of sleep during the day can be a mistake of the ring; the SDK passes it on.
- **Live readings**: `RingManager().readings` gives each one with the time it was taken.
- **History**: up to seven days, read once per sync. Ask for each type in turn. Ignore records from before the ring was paired.
- **No records**: a successful answer with an empty list means that the ring has nothing stored. Keep what the app already saved. `unavailable` means that the ring gives no history through this SDK. It does not mean that nothing was measured: do not show it as zero.
- **Features**: the SDK corrects the feature list of rings known to send a wrong one. `capabilities` has the answer.
- **Battery**: on Android the ring does not report whether it is charging.

## Voice

See the README for the code. These things matter:

- `capabilities.holdToTalk` and `capabilities.ringRecordings` are independent. A ring can keep recordings and still send no sound while its button is held. Use `holdToTalk` alone to decide whether a hold gets its sound from the ring.
- Call `armHoldToTalk` as soon as the ring connects, after every reconnect, and when the destination changes. The ring waits only 350 ms after a press.
- Only the `completed` event means the file is saved.
- Files are WAV: 16 kHz, mono, 16-bit.
- Fetching a recording took about a sixth of its length on Android: five minutes for half an hour. Show the progress and let the user cancel.
- If fetching fails, the recording stays on the ring. Try again.

## Native names

These stay as they are. Changing them breaks existing apps:

- Android package `com.example.yc_product_plugin`, class `YcProductPlugin`
- iOS class `YcProductPlugin`
- Channels `ycaviation.com/yc_product_plugin_method_channel` and `ycaviation.com/yc_product_plugin_event_channel`

SVARA uses the package `com.seeknirvana.vyana_svara`, the class `VyanaSvaraPlugin`, and the channels `vyana_svara/methods` and `vyana_svara/events`.

## Before You Ship

Run `flutter analyze`, `flutter test` and release builds for both platforms. Then, on real rings and on both Android and iPhone:

**PRANA**: scan, connect, reconnect after an app restart, Bluetooth off and on, sync, a live reading, ECG, rename, battery and charging, unpair.

**SVARA**: scan, connect and the pairing prompt, reconnect after an app restart, sync compared with the ring's own totals, each on-demand reading, live heart rate, hold to talk, a recording from the ring, unpair.

**Both**: with both rings nearby, each is listed once and with the right name; unpair one and pair the other, in both directions.

## License Notices

Apps that distribute this SDK must preserve required LGPL-3.0 notices and license copies. If you modify the SDK itself, provide the modified SDK source as required by LGPL-3.0.

This SDK also preserves Yucheng-originated Mulan PSL v2 notices in `LICENSE-MULANPSL-2.0.txt` and `THIRD_PARTY_NOTICES.md`. The notices for SVARA's library are in `packages/vyana_svara/third_party_licenses`.
