# Vyana SDK for PRANA and SVARA Rings

A Flutter SDK for apps that find, connect to and read smart rings from Seek Nirvana.

- **PRANA** is the health ring with ECG. It measures heart rate, blood oxygen, temperature, HRV, blood pressure and more, streams heart rate live, and tracks sports.
- **SVARA** is the voice ring. It has a microphone: hold its button to talk to your app, or record on the ring and fetch the recording later. It also tracks heart rate, blood oxygen, temperature, HRV, stress, steps and sleep. It has no ECG.

One API, `RingManager`, works with both. Your app asks what the paired ring can do and shows only that.

## What Each Ring Can Do

| | PRANA | SVARA |
| --- | --- | --- |
| Heart rate, blood oxygen, temperature, stress on demand | Yes | Yes, a reading takes up to 60 seconds |
| Live heart rate | Yes, streamed | Repeated readings, one after another |
| HRV | On demand and history | History only |
| Steps, distance, calories | Yes | Yes |
| Sleep stages | Yes | Yes |
| Automatic monitoring | Yes | Heart rate, blood oxygen and temperature |
| ECG | Yes | No |
| Blood pressure, blood glucose | Yes | No |
| Sport mode | Yes | No |
| Hold to talk | No | Yes |
| Recordings on the ring | No | Yes |
| Find the ring | Yes | No |
| Rename the ring | Yes | No, keep the name in your app |
| Factory reset | Yes | Yes |
| Erase the ring's history | Yes | No |

PRANA models differ in details; `getDeviceFeature` tells you what the connected ring supports. When a ring cannot do something, the call answers `PluginState.unavailable`. The SDK never makes up a value.

## Quick Start

```yaml
dependencies:
  vyana_sdk:
    git:
      url: https://github.com/SeekNirvana/vyana_sdk.git
      ref: v3.2.0
```

| | Minimum |
| --- | --- |
| Flutter | 3.47.7 is the version it is checked with |
| Android | `minSdk` 26, `compileSdk` 36, Kotlin 2.2. SVARA needs an ARM phone |
| iOS | 15.0, on a real iPhone. The PRANA libraries have no simulator version |

Ask for Bluetooth permission before you scan. On iOS, add `NSBluetoothAlwaysUsageDescription` to `Info.plist`. See [docs/INTEGRATION.md](docs/INTEGRATION.md) for the rest.

### Start, scan and pair

```dart
import 'package:vyana_sdk/vyana_sdk.dart';

final manager = RingManager();

/// Returns what to save, or null if no ring connected.
Future<Map<String, Object?>?> pairFirstRing() async {
  await manager.initialize();
  final rings = await manager.scanDevice(time: 6);
  if (rings.isEmpty) return null;

  final ring = rings.first;
  print('Found ${ring.kind.displayName}: ${ring.name}');
  if (!await manager.connectDevice(ring)) return null;
  return ring.toSaved().toJson();
}
```

### Reconnect at the next launch

```dart
Future<bool> reconnect(Map<String, Object?> json) async {
  final saved = SavedRing.fromJson(json);
  await manager.initialize(savedRing: saved);
  return manager.reconnect(saved);
}
```

### Read health data

```dart
Future<void> readHealth() async {
  final info = await manager.queryDeviceBasicInfo();
  print('Battery: ${info?.data.batteryPower}%');

  final steps = await manager.queryDeviceHealthData(HealthDataType.step);
  if (steps?.statusCode == PluginState.succeed) {
    for (final record in steps!.data.cast<StepDataInfo>()) {
      print('${record.startTimeStamp}: ${record.step} steps');
    }
  }
}
```

### Take a live reading

```dart
Future<void> measureHeartRate() async {
  manager.readings.listen((reading) {
    print('${reading.kind.name}: ${reading.value} at ${reading.takenAt}');
  });
  await manager.appControlMeasureHealthData(
      true, DeviceAppControlMeasureHealthDataType.heartRate);
}
```

### Hold to talk (SVARA)

```dart
Future<void> listenToVoice(String folder) async {
  final voice = manager.voice;
  if (voice == null) return; // this ring has no microphone

  voice.events.listen((event) async {
    if (event.phase == SvaraVoicePhase.completed) {
      print('Saved ${event.file!.path}'); // WAV, 16 kHz, mono
      await voice.handled(event.destination!);
    }
  });
  // Before the first press: the ring waits only 350 ms for an answer.
  await voice.armHoldToTalk(SvaraVoiceDestination.assistant,
      directory: folder);
}
```

### Recordings on the ring (SVARA)

```dart
Future<void> fetchOldestRecording(String folder) async {
  final voice = manager.voice;
  if (voice == null || (await voice.recordings()).count == 0) return;

  // The ring keeps its copy unless you pass deleteFromRing: true.
  final file = await voice.downloadOldest(directory: folder);
  print('${file.duration} recorded at ${file.recordedAt}');
}
```

The user starts and ends recordings on the ring; how depends on the model, for example four taps. An app cannot start one, but `voice.stopRecording()` ends one, for example if it was started by accident.

## One Ring at a Time

Your app has one paired ring. While it is paired, only that ring's native SDK runs, and scans and reconnects look for that kind only. Before switching, the manager shuts the other SDK down completely. With no ring paired, a scan finds both kinds, and each ring is listed once.

Apps written for earlier versions keep working: `VyanaSdk` is unchanged for PRANA rings, and a saved ring without a kind is a PRANA ring. Do not use `VyanaSdk` directly while a SVARA ring is paired.

To build without SVARA, pass `--dart-define=VYANA_SVARA=false`.

## Voice and Privacy

- SVARA audio goes from the ring to your app's own folder over Bluetooth. This SDK does not send it anywhere, and does not use the phone's microphone for it.
- Audio is recorded only while someone holds the button after your app has called `armHoldToTalk`, or when they start a recording on the ring.
- A recording is deleted from the ring only when your app asks, and only after the file is completely saved.
- `startListening` and `startSpeechRecognition`, from the PRANA vendor's SDK, use a cloud speech service. Do not use them for SVARA audio.

## Limits

- Live heart rate on SVARA comes from repeated readings, so there are gaps between values.
- SVARA fills gaps in its HRV history with its own estimates and does not mark them.
- SVARA gives access to its oldest recording only. The next one is available after that one is deleted.
- SVARA keeps about seven days of history, which can include days before it was paired with your app. Some rings give no history: check `capabilities`, and save live readings as they arrive.
- Android allows an app five scan starts in 30 seconds. `scanDelay` tells you how long the next scan will wait.
- **Not a medical device.** The data is for general wellness. Do not use it for diagnosis, treatment or emergencies.

## Documentation

- [docs/INTEGRATION.md](docs/INTEGRATION.md): setup, saved rings, permissions, and what to check before a release.
- [docs/NATIVE_ARTIFACTS.md](docs/NATIVE_ARTIFACTS.md): the native libraries in this repository.
- [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md): notices for third-party code and libraries.
- [CHANGELOG.md](CHANGELOG.md): changes in each version.

Do not remove native libraries without a review and a test on real rings.

## License

The Vyana SDK distribution is licensed under the GNU Lesser General Public License v3.0. Apps that distribute this SDK must preserve the required SDK notices and license copies, and must provide source for SDK changes as required by LGPL-3.0.

This SDK also contains upstream Yucheng-originated code and artifacts made available under the Mulan Permissive Software License v2. The English Mulan PSL v2 text is preserved in `LICENSE-MULANPSL-2.0.txt`.

SVARA support includes a separate vendor library. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
