import 'dart:async';

import 'package:flutter/services.dart';

import 'svara_conversions.dart';
import 'svara_models.dart';

/// Talks to a SVARA ring.
///
/// Nothing native exists until [start], and nothing is left after [stop]: the
/// ring SDK can reconnect to a paired ring by itself, so it must not exist
/// while another ring is in use.
class SvaraRing {
  SvaraRing({MethodChannel? methods, EventChannel? events})
      : _methods = methods ?? const MethodChannel('vyana_svara/methods'),
        _events = events ?? const EventChannel('vyana_svara/events');

  final MethodChannel _methods;
  final EventChannel _events;

  late final Stream<SvaraEvent> _stream = _events
      .receiveBroadcastStream()
      .map((event) => svaraEvent((event as Map).cast<Object?, Object?>()))
      .where((event) => event != null)
      .cast<SvaraEvent>();

  /// Everything the ring reports. Listen before [start] to miss nothing.
  Stream<SvaraEvent> get events => _stream;

  // Lifetime

  Future<void> start() => _call('start');

  /// Disconnects and removes the ring SDK completely. Safe to call at any time.
  Future<void> stop() => _call('stop');

  /// A [SvaraConnection] value. Does not create the ring SDK.
  Future<int> connectionState() async =>
      await _call<int>('state') ?? SvaraConnection.off;

  // Pairing

  Future<List<SvaraDevice>> scan(Duration time) async {
    final found =
        await _call<List<Object?>>('scan', {'millis': time.inMilliseconds});
    return [
      for (final device in found ?? const <Object?>[])
        SvaraDevice.fromMap((device as Map).cast<Object?, Object?>())
    ];
  }

  Future<void> stopScan() => _call('stopScan');

  /// Connects to a ring from the latest [scan].
  Future<void> connect(String id) => _call('connect', {'id': id});

  /// Connects to a saved ring. Looks for it for at most [timeout]; false when
  /// it was not found or did not connect.
  Future<bool> reconnect(
      {required String id,
      String macAddress = '',
      Duration timeout = const Duration(seconds: 20)}) async {
    return await _call<bool>('reconnect', {
          'id': id,
          'macAddress': macAddress,
          'millis': timeout.inMilliseconds,
        }) ??
        false;
  }

  Future<void> disconnect() => _call('disconnect');

  /// Clears the pairing on the ring and on the phone, then disconnects.
  Future<SvaraUnpairResult> unpair() async {
    final map = await _call<Map<Object?, Object?>>('unpair');
    return SvaraUnpairResult(manualStepNeeded: map?['manualStep'] == true);
  }

  // Ring

  Future<SvaraSummary> summary() async =>
      SvaraSummary.fromMap(await _call<Map<Object?, Object?>>('summary') ?? {});

  Future<void> factoryReset() => _call('factoryReset');

  // Health

  /// Today's records and those of the [days] - 1 days before (at most 7 days).
  /// All or nothing: a failed day fails the call, so that a gap in the transfer
  /// is never mistaken for a day without data.
  Future<List<SvaraSample>> history({int days = 7}) async {
    final samples = await _call<List<Object?>>('history', {'days': days});
    return [
      for (final sample in samples ?? const <Object?>[])
        SvaraSample.fromMap((sample as Map).cast<Object?, Object?>())
    ];
  }

  Future<SvaraActivity> activity() async {
    final map = await _call<Map<Object?, Object?>>('activity') ?? const {};
    final sample = SvaraSample.fromMap(map);
    return SvaraActivity(
      takenAt: _takenAt(map),
      steps: sample.steps,
      calories: sample.calories,
      distance: sample.distance,
    );
  }

  /// Starts one reading. The ring measures for up to 60 seconds and reports
  /// through [events].
  Future<void> startMeasurement(SvaraMeasurement kind) =>
      _call('startMeasurement', {'kind': kind.name});

  Future<void> stopMeasurement(SvaraMeasurement kind) =>
      _call('stopMeasurement', {'kind': kind.name});

  /// Sets the ring's own schedule and returns what the ring stored.
  Future<SvaraSchedule> setMonitoring(SvaraMonitor metric,
      {required bool enabled, required int intervalMinutes}) async {
    final map = await _call<Map<Object?, Object?>>('setMonitoring', {
          'metric': metric.name,
          'enabled': enabled,
          'interval': intervalMinutes,
        }) ??
        const {};
    return SvaraSchedule(
        enabled: map['enabled'] == true,
        intervalMinutes: (map['interval'] as num?)?.toInt() ?? 0);
  }

  // Voice

  /// Accepts holds of the ring's button from now on. The choice is kept in
  /// native code because the ring waits only 350 ms for it.
  ///
  /// Files go to [directory]. With [streamAudio] the audio also arrives as
  /// [SvaraVoicePhase.audio] events while the user speaks.
  Future<void> armHoldToTalk(SvaraVoiceDestination destination,
          {required String directory, bool streamAudio = false}) =>
      _call('armHoldToTalk', {
        'destination': destination.name,
        'directory': directory,
        'stream': streamAudio,
      });

  Future<void> disarmHoldToTalk() => _call('disarmHoldToTalk');

  /// Tells the ring that the app has finished with the last hold.
  Future<void> voiceHandled(SvaraVoiceDestination destination) =>
      _call('voiceHandled', {'destination': destination.name});

  // Recordings stored on the ring

  Future<SvaraRecordings> recordings() async {
    final map = await _call<Map<Object?, Object?>>('recordings') ?? const {};
    return SvaraRecordings(
        count: (map['count'] as num?)?.toInt() ?? 0,
        isRecording: map['recording'] == true);
  }

  /// Ends the recording the ring is making; false when it makes none.
  Future<bool> stopRecording() async =>
      await _call<bool>('stopRecording') ?? false;

  /// Saves the oldest recording to [directory] as a WAV file. The ring keeps
  /// its copy unless [deleteFromRing] is true; then it is deleted once the file
  /// is safely saved. See [SvaraAudioFile.deletedFromRing].
  Future<SvaraAudioFile> downloadOldestRecording(
      {required String directory, bool deleteFromRing = false}) async {
    final map = await _call<Map<Object?, Object?>>('downloadOldest', {
      'directory': directory,
      'delete': deleteFromRing,
    });
    return svaraAudioFile(map ?? const {});
  }

  /// Deletes the oldest recording from the ring if it is still the one [saved]
  /// was made from; false, and nothing deleted, if it is not.
  Future<bool> deleteOldestRecording(SvaraAudioFile saved) async =>
      await _call<bool>('deleteOldest', {'id': saved.id}) ?? false;

  Future<void> cancelDownload() => _call('cancelDownload');

  Future<T?> _call<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await _methods.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw svaraException(
          error.code, error.message ?? '', error.details == true);
    }
  }
}

/// Native error names to one spelling: Android's `NOT_CONNECTED` and iOS's
/// `notConnected` are the same thing.
SvaraException svaraException(String code, String message, bool retryable) {
  var name = code;
  if (code.contains('_') || code == code.toUpperCase()) {
    final words = code.toLowerCase().split('_');
    name = words.first +
        words
            .skip(1)
            .where((word) => word.isNotEmpty)
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join();
  }
  return SvaraException(name, message, retryable: retryable);
}

DateTime _takenAt(Map<Object?, Object?> map) {
  final seconds = map['t'];
  return seconds is num && seconds > 0
      ? DateTime.fromMillisecondsSinceEpoch(
          svaraEpochSeconds(seconds.toInt()) * 1000)
      : DateTime.now();
}

SvaraAudioFile svaraAudioFile(Map<Object?, Object?> map) => SvaraAudioFile(
      path: map['path'] as String? ?? '',
      duration: Duration(milliseconds: (map['millis'] as num?)?.toInt() ?? 0),
      recordedAt: _takenAt(map),
      id: map['id'] as String? ?? '',
      deletedFromRing: map['deleted'] == true,
    );

T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// Reads one native event, or null when this version does not know it.
SvaraEvent? svaraEvent(Map<Object?, Object?> map) {
  switch (map['type']) {
    case 'connection':
      final device = map['device'];
      return SvaraConnectionEvent(
        (map['state'] as num?)?.toInt() ?? SvaraConnection.off,
        device: device is Map
            ? SvaraDevice.fromMap(device.cast<Object?, Object?>())
            : null,
      );
    case 'reading':
      final kind = _byName(SvaraMeasurement.values, map['kind']);
      final value = map['value'];
      // Zero is "no value", never a reading.
      if (kind == null || value is! num || value <= 0) return null;
      return SvaraReadingEvent(kind, value, _takenAt(map));
    case 'measurement':
      final kind = _byName(SvaraMeasurement.values, map['kind']);
      final state = _byName(SvaraMeasurementState.values, map['state']);
      if (kind == null || state == null) return null;
      return SvaraMeasurementEvent(kind, state);
    case 'pairing':
      final state = _byName(SvaraPairing.values, map['state']);
      return state == null ? null : SvaraPairingEvent(state);
    case 'recordingCount':
      return SvaraRecordingCountEvent((map['count'] as num?)?.toInt() ?? 0);
    case 'download':
      return SvaraDownloadProgressEvent((map['received'] as num?)?.toInt() ?? 0,
          (map['total'] as num?)?.toInt());
    case 'voice':
      final phase = _byName(SvaraVoicePhase.values, map['phase']);
      if (phase == null) return null;
      final error = map['error'];
      final file = map['file'];
      return SvaraVoiceEvent(
        phase,
        sessionId: map['session'] as String? ?? '',
        destination: _byName(SvaraVoiceDestination.values, map['destination']),
        pcm: map['pcm'] as List<int>?,
        file:
            file is Map ? svaraAudioFile(file.cast<Object?, Object?>()) : null,
        error: error is Map
            ? svaraException(error['code'] as String? ?? 'failed',
                error['message'] as String? ?? '', error['retryable'] == true)
            : null,
      );
  }
  return null;
}
