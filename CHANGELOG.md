## 3.2.0

- Android and iOS: recordings that the ring makes by itself, on the SVARA ring
  described under 3.0.1. Four taps start one and four more end it. The ring does
  not list them, so `capabilities.ringRecordings` was false; it is now true, and
  counting, fetching and deleting recordings work as on other SVARA rings.
- iOS: the SDK fetches the recordings of that ring itself, because the vendor's
  library refuses to. They are saved as the ring recorded them. On Android the
  vendor's library also reduces noise.
- Recordings of that ring are tested with the ring on Android. On iOS they are
  not yet: listen to a copy before you let your app delete one from the ring.
- `RingVoice.stopRecording()` ends a recording that the ring is making.
- **Check your app:** `capabilities.ringRecordings` can now be true while
  `capabilities.holdToTalk` is false. Do not take recordings as a sign that the
  ring sends sound while its button is held: that ring does not, so an app that
  waits for it gets nothing.

## 3.1.0

- Android and iOS: sleep stages, HRV, heart rate, blood oxygen, steps, distance and
  calories from the history of the SVARA ring described under 3.0.1. That ring
  keeps them in its own format, which its vendor's library does not read.
  `capabilities.sleep` and `capabilities.hrvHistory` are now true for it.
- The scale of that ring's HRV is unconfirmed. The SDK doubles the stored value,
  as it does for other SVARA rings, but nothing shows yet that this is right for
  this ring. Do not rely on the absolute values.
- `CombinedDataDataInfo.stress`: the stress index the SVARA ring works out
  itself, 1 to 100, for each history record. It is null for PRANA and when the
  ring stored none. `capabilities.stress` still says only whether a stress
  reading can be started.
- The times in that history are the start of each five minutes, although the ring
  stores the end.
- Not given, because the ring only fills them in: temperature (always the same
  value) and breathing (a quarter of the heart rate).
- iOS: heart rate and blood oxygen on demand and as automatic monitoring, and
  today's step total, work on that ring too. The vendor's library refuses them
  there, so the SDK sends these commands itself, over a second CoreBluetooth
  connection next to the vendor's. Other rings do not use it.
- iOS: `unpair()` of a SVARA ring also sets `manualStepNeeded` when the iPhone
  stays connected to the ring although the vendor's library sees no pairing.
- iOS: run `pod install` after updating, because the SDK has new files.

## 3.0.1

SVARA fixes, found on a ring with firmware 152 that answers with customer 42458
and product 40961 (it advertises 58 and 72).

- Android: heart rate and blood oxygen work on that ring, on demand and as
  automatic monitoring, and so does today's step total. The ring lists only
  stress as a feature, so they were refused. The SDK now has a table of rings whose list is known to be wrong.
  Other rings, and this one with other firmware, are taken at their word.
- That ring no longer offers stress, on Android and iOS: it gives no value.
- The ring's message that a reading on its own schedule is finished now arrives,
  as the reading itself did.
- Automatic monitoring switches off schedules for what the ring does not
  support.
- Android: a ring that does not know the command for history no longer loses its
  connection when history is read. The answer is `unavailable`. An empty list
  means that the ring has no records.
- Android: a scan also lists a ring that is paired in system Bluetooth but was
  not used by this app before, for example after a reinstall.
- `capabilities.steps` no longer means that the ring also gives history. That
  ring gives only today's total, through `realTimeDataUpload`; asking it for step
  history answers `unavailable`.
- iOS refuses heart rate, blood oxygen and steps on that ring in this version.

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
