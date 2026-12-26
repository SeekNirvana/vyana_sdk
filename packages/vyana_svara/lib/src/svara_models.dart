/// A SVARA call that did not succeed.
class SvaraException implements Exception {
  const SvaraException(this.code, this.message, {this.retryable = false});

  /// The native error's name in lower camel case, such as `notConnected`,
  /// `busy`, `unsupportedOperation` or `noRecordingFile`; the same on Android
  /// and iOS.
  final String code;
  final String message;
  final bool retryable;

  bool get isUnsupported => code == 'unsupportedOperation';

  @override
  String toString() => 'SvaraException($code, $message)';
}

/// The values shared by both platforms' connection states. The numbers are
/// those of `BluetoothState` in vyana_sdk.
class SvaraConnection {
  static const int off = 0;
  static const int on = 1;
  static const int connected = 2;
  static const int connectFailed = 3;
  static const int disconnected = 4;
}

class SvaraDevice {
  const SvaraDevice({
    required this.id,
    required this.name,
    this.macAddress = '',
    this.rssi = 0,
    this.firmwareVersion = '',
  });

  /// What [SvaraRing.connect] takes: the Bluetooth address on Android, the
  /// CoreBluetooth identifier on iOS.
  final String id;
  final String name;

  /// The ring's own address, or empty when it did not report one.
  final String macAddress;
  final int rssi;
  final String firmwareVersion;

  factory SvaraDevice.fromMap(Map<Object?, Object?> map) => SvaraDevice(
        id: _string(map['id']),
        name: _string(map['name']),
        macAddress: _string(map['macAddress']).toUpperCase(),
        rssi: _int(map['rssi']),
        firmwareVersion: _string(map['firmwareVersion']),
      );
}

/// What the connected ring says it can do.
class SvaraFeatures {
  const SvaraFeatures({
    this.heartRate = false,
    this.bloodOxygen = false,
    this.temperature = false,
    this.stress = false,
    this.hrv = false,
    this.history = false,
    this.steps = false,
    this.holdToTalk = false,
    this.ringRecordings = false,
    this.factoryReset = false,
  });

  final bool heartRate;
  final bool bloodOxygen;
  final bool temperature;
  final bool stress;
  final bool hrv;
  final bool history;

  /// Today's step total. A ring can have it without [history].
  final bool steps;
  final bool holdToTalk;
  final bool ringRecordings;
  final bool factoryReset;

  factory SvaraFeatures.fromMap(Map<Object?, Object?> map) => SvaraFeatures(
        heartRate: map['heartRate'] == true,
        bloodOxygen: map['bloodOxygen'] == true,
        temperature: map['temperature'] == true,
        stress: map['stress'] == true,
        hrv: map['hrv'] == true,
        history: map['history'] == true,
        steps: map['steps'] == true,
        holdToTalk: map['holdToTalk'] == true,
        ringRecordings: map['ringRecordings'] == true,
        factoryReset: map['factoryReset'] == true,
      );
}

class SvaraSummary {
  const SvaraSummary({
    required this.batteryPercent,
    required this.firmwareVersion,
    required this.features,
    this.charging,
    this.macAddress = '',
  });

  final int batteryPercent;

  /// Null when the platform's ring SDK does not report it (Android).
  final bool? charging;
  final String firmwareVersion;
  final String macAddress;
  final SvaraFeatures features;

  factory SvaraSummary.fromMap(Map<Object?, Object?> map) => SvaraSummary(
        batteryPercent: _int(map['batteryPercent']),
        charging: map['charging'] as bool?,
        firmwareVersion: _string(map['firmwareVersion']),
        macAddress: _string(map['macAddress']).toUpperCase(),
        features: SvaraFeatures.fromMap(
            (map['features'] as Map?)?.cast<Object?, Object?>() ?? const {}),
      );
}

/// One history record, exactly as the ring reported it. Zero means "no value"
/// for everything except the counters.
class SvaraSample {
  const SvaraSample({
    required this.deviceLocalSeconds,
    this.steps = 0,
    this.calories = 0,
    this.distance = 0,
    this.sleepStage,
    this.heartRate = 0,
    this.bloodOxygen = 0,
    this.temperature,
    this.rawHrv = 0,
    this.stress = 0,
  });

  /// The ring's wall clock, as seconds on the Unix scale. Not UTC: convert
  /// with [svaraEpochSeconds].
  final int deviceLocalSeconds;

  /// Running totals since midnight, not amounts for this record.
  final int steps;
  final int calories;
  final int distance;

  /// 0 unknown, 1 awake, 2 REM, 3 light, 4 deep. Null when the ring kept no
  /// sleep record for this moment, only others.
  final int? sleepStage;
  final int heartRate;
  final int bloodOxygen;
  final double? temperature;

  /// Half the RMSSD in milliseconds, on both platforms. Use
  /// [svaraHrvMillis].
  final int rawHrv;
  final int stress;

  factory SvaraSample.fromMap(Map<Object?, Object?> map) => SvaraSample(
        deviceLocalSeconds: _int(map['t']),
        steps: _int(map['steps']),
        calories: _int(map['calories']),
        distance: _int(map['distance']),
        sleepStage: (map['sleep'] as num?)?.toInt(),
        heartRate: _int(map['hr']),
        bloodOxygen: _int(map['spo2']),
        temperature: (map['temp'] as num?)?.toDouble(),
        rawHrv: _int(map['hrv']),
        stress: _int(map['stress']),
      );
}

/// Today's running totals.
class SvaraActivity {
  const SvaraActivity(
      {required this.takenAt,
      required this.steps,
      required this.calories,
      required this.distance});

  final DateTime takenAt;
  final int steps;
  final int calories;
  final int distance;
}

/// What a reading can be started for. HRV has no on-demand reading.
enum SvaraMeasurement { heartRate, bloodOxygen, temperature, stress }

enum SvaraMeasurementState { measuring, completed, stopped, failed }

/// Metrics the ring can measure by itself on a schedule.
enum SvaraMonitor { heartRate, bloodOxygen, temperature }

class SvaraSchedule {
  const SvaraSchedule({required this.enabled, required this.intervalMinutes});

  final bool enabled;
  final int intervalMinutes;
}

class SvaraUnpairResult {
  const SvaraUnpairResult({required this.manualStepNeeded});

  /// The phone still lists the ring in its Bluetooth settings; the user has to
  /// remove ("forget") it there.
  final bool manualStepNeeded;
}

/// Where the audio of a hold goes. Chosen before the press.
enum SvaraVoiceDestination { assistant, voiceNote }

/// Audio saved on the phone: 16 kHz, mono, 16-bit PCM in a WAV file.
class SvaraAudioFile {
  const SvaraAudioFile({
    required this.path,
    required this.duration,
    required this.recordedAt,
    this.id = '',
    this.deletedFromRing = false,
  });

  final String path;
  final Duration duration;

  /// When it was recorded.
  final DateTime recordedAt;

  /// Identifies a recording stored on the ring, for
  /// [SvaraRing.deleteOldestRecording]. Empty for hold-to-talk audio, which
  /// the ring does not keep.
  final String id;

  /// The ring confirmed that it deleted its copy. False also when deleting was
  /// asked for and the ring did not confirm it; the file is good either way.
  final bool deletedFromRing;
}

/// What the ring holds. It reports a count, not a list.
class SvaraRecordings {
  const SvaraRecordings({required this.count, required this.isRecording});

  final int count;

  /// The ring is recording at this moment.
  final bool isRecording;
}

/// Something the ring or its connection reported.
sealed class SvaraEvent {
  const SvaraEvent();
}

/// Bluetooth or the connection changed; [state] is a [SvaraConnection] value.
class SvaraConnectionEvent extends SvaraEvent {
  const SvaraConnectionEvent(this.state, {this.device});
  final int state;

  /// The ring, when [state] is connected.
  final SvaraDevice? device;
}

/// A live reading with the time the ring took it.
class SvaraReadingEvent extends SvaraEvent {
  const SvaraReadingEvent(this.kind, this.value, this.takenAt);
  final SvaraMeasurement kind;
  final num value;
  final DateTime takenAt;
}

class SvaraMeasurementEvent extends SvaraEvent {
  const SvaraMeasurementEvent(this.kind, this.state);
  final SvaraMeasurement kind;
  final SvaraMeasurementState state;
}

/// Android is asking to pair the ring in system Bluetooth.
enum SvaraPairing { requested, paired, refused, notNeeded }

class SvaraPairingEvent extends SvaraEvent {
  const SvaraPairingEvent(this.state);
  final SvaraPairing state;
}

/// The number of recordings on the ring changed.
class SvaraRecordingCountEvent extends SvaraEvent {
  const SvaraRecordingCountEvent(this.count);
  final int count;
}

class SvaraDownloadProgressEvent extends SvaraEvent {
  const SvaraDownloadProgressEvent(this.received, this.total);
  final int received;

  /// Null until the ring says how much there is.
  final int? total;
}

enum SvaraVoicePhase { pressed, started, audio, released, completed, failed }

/// One step of a hold-to-talk session.
class SvaraVoiceEvent extends SvaraEvent {
  const SvaraVoiceEvent(
    this.phase, {
    required this.sessionId,
    this.destination,
    this.pcm,
    this.file,
    this.error,
  });

  final SvaraVoicePhase phase;

  /// The same for every event of one hold. Empty on [SvaraVoicePhase.pressed]
  /// and [SvaraVoicePhase.released], which report the button only.
  final String sessionId;

  /// Null when the ring's button was held while nothing was armed.
  final SvaraVoiceDestination? destination;

  /// 16 kHz mono 16-bit little-endian audio, with [SvaraVoicePhase.audio].
  final List<int>? pcm;

  /// The saved file, with [SvaraVoicePhase.completed].
  final SvaraAudioFile? file;

  final SvaraException? error;
}

String _string(Object? value) => value is String ? value : '';
int _int(Object? value) => value is num ? value.toInt() : 0;
