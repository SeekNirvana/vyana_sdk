## 3.0.0

SVARA support: a second kind of ring, with a microphone. PRANA rings work as
before.

- New `RingManager`: one entry point for both kinds. It lists all rings in one
  scan, keeps one ring active, and tells what the paired ring can do
  (`capabilities`). It has the method names of `VyanaSdk`.
- SVARA: pairing, reconnecting, battery, on-demand and repeated readings,
  automatic monitoring, history (steps, sleep, heart rate, blood oxygen,
  temperature, HRV) and unpairing, in PRANA's data types.
- SVARA voice (`RingManager().voice`): hold to talk, and recordings stored on
  the ring, saved as 16 kHz WAV files.
- `readings`: live readings of either ring with the time they were taken.
- PRANA: new `reconnectDevice` connects to a saved ring without a scan. It
  answers once, with `false` after 15 seconds at most.
- `VyanaSdk` is unchanged and still works on its own for PRANA rings. Rings
  saved without a kind are PRANA rings.
- `--dart-define=VYANA_SVARA=false` builds an app without SVARA.
- **Requirements**: Android `compileSdk` 36 and Kotlin 2.2; iOS 15.0.
- Comments and messages in the SDK's own code are now in English, and so are the
  comments in the vendors' iOS header files.
- Checks for pushes and pull requests on GitHub.

## 0.2.9

- Android: PRANA rings are found on phones that have not cached the ring's
  name. The ring SDK's scanner drops any device whose
  `BluetoothDevice.getName()` is empty, which some phones (a Huawei Mate 9,
  confirmed 19 Nov) report for a ring they have never connected to. A second
  scan, run beside the SDK's for the same seconds, lists those rings using the
  SDK's own advertisement check and the name the ring advertises.
- Android: `scanDevice` answers with an empty list when Bluetooth permission is
  missing, instead of never answering.

## 0.2.8

- Android: a live glucose test now arrives with its decimal (5.6, not 5). The
  ring sends mmol/L x10 and the plugin was integer-dividing it. The temperature
  in the same packet is no longer dropped.
- Blood pressure and HRV from one ring packet are sent together; blood pressure
  used to be dropped when HRV was present.

## 0.2.6

- Fixed a compile error in v0.2.5: getECGResult returned PluginResponse(statusCode, null) but PluginResponse.data is non-nullable. It now returns null when the AI diagnosis is not yet a Map, so callers retry cleanly.

## 0.2.5

- Fixed `getECGResult` crashing with "type 'String' is not a subtype of Map"
  when the on-device AI diagnosis is not ready yet (native returns an empty
  string for `data`). The cast is now guarded and returns a null result so the
  caller can retry until a valid diagnosis arrives, instead of throwing.

## 0.2.4

- Fixed iOS build break in `getDeviceFeature`: the capability map literal was
  written as `return` on its own line followed by `[` on the next, which Swift
  treats as a separate expression. Benign as a warning, but fatal once the host
  app's Pods project elevates warnings — now `return [` on one line.

## 0.2.3

- Fixed Android realtime data streaming (`realTimeDataUpload`): the Flutter
  `DeviceRealTimeDataType` enum index was passed straight to the SDK's
  `appRealDataFromDevice`, which expects a `Constants.DATATYPE.Real_Upload*`
  code (1536+). Index 1 (heartRate) was therefore never interpreted as
  `Real_UploadHeart` (1537), so continuous HR never streamed during an
  activity session. Now translated (iOS already used matching raw values).

## 0.2.2

- Fixed iOS ring capability detection so ad-hoc HR/SpO2/etc. tests appear.
  `getDeviceFeature` now polls the peripheral's `supportItems` until the SDK has
  populated it (from advertisement/scan data and the post-connect handshake)
  instead of returning an all-false map on the first read. This previously broke
  capability detection — and, because the app gates one-shot measurements on
  those flags, ad-hoc tests — whenever the ring was reached via auto-reconnect
  without a fresh scan.
- `getDeviceFeature` now reports `PluginState.unavailable` (rather than a bogus
  `succeed` with every flag false) when the capability bitmap has not populated,
  letting the Flutter layer distinguish "not ready, retry" from "unsupported".

## 0.2.1

- Fixed iOS Bluetooth readiness reporting so an already-connected PRANA
  peripheral is exposed to Flutter as `BluetoothState.connected`.

## 0.2.0

- Renamed the Flutter package from `yc_product_plugin` to `vyana_sdk`.
- Added `package:vyana_sdk/vyana_sdk.dart` as the recommended public import.
- Kept native Android package names, native plugin class names, and method channels unchanged for runtime compatibility.
- Updated Android Gradle local artifact lookup and iOS podspec naming for the new Flutter package name.
- Updated docs to reference the Git-backed `vyana_sdk` package.

## 0.1.0-vyana.1

- Created the Vyana-maintained internal SDK package from the working Yucheng Flutter plugin used by the Vyana app.
- Excluded the upstream example app so the Vyana app can be added as the canonical example later.
- Preserved Android AAR/JAR/SO artifacts and iOS vendored frameworks as currently referenced by the plugin build files.
- Added PRANA-focused SDK documentation, LGPL-3.0 licensing files, Vyana notice, Mulan PSL v2 preservation, and native artifact inventory.
- Included the Android scan bookkeeping fix currently used by the Vyana app.
