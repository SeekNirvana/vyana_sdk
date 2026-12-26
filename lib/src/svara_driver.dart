import 'dart:async';
import 'dart:collection';

import 'package:vyana_svara/vyana_svara.dart';

import '../yc_product_plugin_data_type.dart';
import 'ring_driver.dart';
import 'ring_models.dart';

/// Key of the time a live reading was taken, in the event maps SVARA sends:
/// milliseconds since the Unix epoch. PRANA's events do not have it.
const String kReadingTakenAtKey = 'takenAt';

/// SVARA rings, in the formats PRANA's data already has.
class SvaraDriver implements RingDriver {
  SvaraDriver({SvaraRing? ring, DateTime Function()? now})
      : ring = ring ?? SvaraRing(),
        _now = now ?? DateTime.now;

  final SvaraRing ring;
  final DateTime Function() _now;

  StreamSubscription<SvaraEvent>? _subscription;
  void Function(dynamic event)? _onEvent;
  bool _isStarted = false;
  SvaraFeatures? _features;

  @override
  RingKind get kind => RingKind.svara;

  @override
  RingCapabilities get capabilities {
    final features = _features;
    if (features == null) return RingCapabilities.svara;
    return RingCapabilities(
      heartRate: features.heartRate,
      bloodOxygen: features.bloodOxygen,
      temperature: features.temperature,
      stress: features.stress,
      hrvHistory: features.hrv,
      steps: features.steps,
      sleep: features.history,
      factoryReset: features.factoryReset,
      holdToTalk: features.holdToTalk,
      ringRecordings: features.ringRecordings,
    );
  }

  @override
  int get scanStarts => 1;

  @override
  bool get isStarted => _isStarted;

  @override
  Future<void> start(void Function(dynamic event) onEvent,
      {required bool isLogEnable}) async {
    if (_isStarted) return;
    _onEvent = onEvent;
    _subscription = ring.events.listen(_handle, onError: (Object _) {});
    try {
      await ring.start();
      _isStarted = true;
    } on Object {
      await _subscription?.cancel();
      _subscription = null;
      rethrow;
    }
  }

  @override
  Future<void> shutDown() async {
    if (!_isStarted) return;
    _isStarted = false;
    _forgetConnection();
    _features = null;
    try {
      await ring.stop().timeout(const Duration(seconds: 10));
    } on Object {
      // Nothing more can be done; the native side has already let go of it.
    }
    await _subscription?.cancel();
    _subscription = null;
  }

  // Pairing

  @override
  Future<List<BluetoothDevice>?> scanDevice({required int time}) async {
    final List<SvaraDevice> found;
    try {
      found = await ring.scan(Duration(seconds: time));
    } on SvaraException {
      // As PRANA does when Bluetooth is off or not permitted.
      return const [];
    }
    return [
      for (final device in found) DiscoveredRing.fromMap(kind, _map(device))
    ];
  }

  Map<String, Object?> _map(SvaraDevice device) => {
        'name': device.name.isEmpty ? kind.displayName : device.name,
        'macAddress':
            device.macAddress.isEmpty ? _macIn(device.id) : device.macAddress,
        'deviceIdentifier': device.id,
        'rssiValue': device.rssi,
      };

  // Android's identifier is an address; iOS's is not.
  String _macIn(String id) => id.contains(':') ? id.toUpperCase() : '';

  @override
  Future<void> stopScanDevice() => ring.stopScan();

  @override
  Future<bool?> connectDevice(BluetoothDevice device) async {
    try {
      await ring.connect(device.deviceIdentifier);
    } on SvaraException {
      return false;
    }
    await _learnFeatures();
    return true;
  }

  @override
  Future<bool> reconnect(SavedRing saved) async {
    try {
      final connected = await ring.reconnect(
          id: saved.deviceIdentifier, macAddress: saved.macAddress);
      if (connected) await _learnFeatures();
      return connected;
    } on SvaraException {
      return false;
    }
  }

  Future<void> _learnFeatures() async {
    try {
      _features = (await ring.summary()).features;
    } on SvaraException {
      // Asked again with the next basic-info query.
    }
  }

  @override
  Future<bool?> disconnectDevice() async {
    try {
      await ring.disconnect();
      return true;
    } on SvaraException catch (error) {
      return error.code == 'notConnected';
    }
  }

  @override
  Future<RingUnpairResult> unpair() async {
    try {
      final result = await ring.unpair();
      return RingUnpairResult(
          unpaired: true, manualStepNeeded: result.manualStepNeeded);
    } on SvaraException {
      return const RingUnpairResult(unpaired: false);
    }
  }

  @override
  Future<int?> getBluetoothState() => ring.connectionState();

  // Ring

  @override
  Future<DeviceFeature?> getDeviceFeature() async {
    if (_features == null) await _learnFeatures();
    final features = _features;
    if (features == null) return null;
    return DeviceFeature.fromJson(_Flags({
      if (features.heartRate) ...[
        'isSupportHeartRate',
        'isSupportStartHeartRateMeasurement',
      ],
      if (features.bloodOxygen) ...[
        'isSupportBloodOxygen',
        'isSupportStartBloodOxygenMeasurement',
      ],
      if (features.temperature) ...[
        'isSupportTemperature',
        'isSupportStartBodyTemperatureMeasurement',
      ],
      if (features.stress) ...[
        'isSupportPressure',
        'isSupportStartPressureMeasurement',
      ],
      if (features.hrv) 'isSupportHRV',
      if (features.steps) 'isSupportStep',
      if (features.history) 'isSupportSleep',
      if (features.factoryReset) 'isSupportFactorySettings',
    }));
  }

  @override
  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo() async {
    try {
      final summary = await ring.summary();
      _features = summary.features;
      return PluginResponse(PluginState.succeed, _SvaraBasicInfo(summary));
    } on SvaraException catch (error) {
      return PluginResponse(_stateOf(error), DeviceBasicInfo.fromJson({}));
    }
  }

  @override
  Future<PluginResponse<String>?> queryDeviceMacAddress() async {
    try {
      final mac = (await ring.summary()).macAddress;
      return PluginResponse(
          mac.isEmpty ? PluginState.unavailable : PluginState.succeed, mac);
    } on SvaraException catch (error) {
      return PluginResponse(_stateOf(error), '');
    }
  }

  @override
  Future<PluginResponse?> restoreFactorySettings() =>
      _answer(() async => ring.factoryReset());

  // History

  // One read brings every kind of record, and a sync asks for them one by one,
  // so the same read answers each kind once.
  Future<List<SvaraSample>>? _history;
  DateTime? _historyReadAt;
  final Set<int> _served = {};

  Future<List<SvaraSample>> _historyFor(int type) {
    final readAt = _historyReadAt;
    final isFresh = _history != null &&
        readAt != null &&
        _now().difference(readAt) < const Duration(minutes: 2) &&
        !_served.contains(type);
    if (!isFresh) {
      _served.clear();
      _historyReadAt = _now();
      final read = ring.history();
      _history = read;
      read.then<void>((_) {}, onError: (Object _) {
        if (identical(_history, read)) _history = null;
      });
    }
    _served.add(type);
    return _history!;
  }

  @override
  Future<PluginResponse<List>?> queryDeviceHealthData(
      int healthDataType) async {
    final List Function(List<SvaraSample>) convert;
    switch (healthDataType) {
      case HealthDataType.step:
        convert = _steps;
      case HealthDataType.sleep:
        convert = _sleep;
      case HealthDataType.heartRate:
        convert = _heartRates;
      case HealthDataType.combinedData:
        convert = _combined;
      default:
        return PluginResponse(PluginState.unavailable, const []);
    }
    try {
      return PluginResponse(
          PluginState.succeed, convert(await _historyFor(healthDataType)));
    } on SvaraException catch (error) {
      return PluginResponse(_stateOf(error), const []);
    }
  }

  List<StepDataInfo> _steps(List<SvaraSample> samples) => [
        for (final record in svaraStepRecords(samples))
          StepDataInfo.fromJson({
            'startTimeStamp': record.start,
            'endTimeStamp': record.end,
            'step': record.steps,
            'distance': record.distance,
            'calories': record.calories,
          })
      ];

  List<SleepDataInfo> _sleep(List<SvaraSample> samples) {
    // Seven days are read: today and the six before it.
    final today = _now();
    final historyStart = DateTime.utc(today.year, today.month, today.day - 6)
            .millisecondsSinceEpoch ~/
        1000;
    return [
      for (final session
          in svaraSleepSessions(samples, historyStart: historyStart))
        SleepDataInfo.fromJson({
          'isNewSleepProtocol': true,
          'startTimeStamp': session.start,
          'endTimeStamp': session.end,
          'deepSleepSeconds': session.secondsOf(SvaraSleepStage.deep),
          'lightSleepSeconds': session.secondsOf(SvaraSleepStage.light),
          'remSleepSeconds': session.secondsOf(SvaraSleepStage.rem),
          'detail': [
            for (final segment in session.segments)
              {
                'startTimeStamp': segment.start,
                'duration': segment.duration,
                'sleepType': _sleepTypes[segment.stage],
              }
          ],
        })
    ];
  }

  static const Map<SvaraSleepStage, int> _sleepTypes = {
    SvaraSleepStage.unknown: 0, // not one of PRANA's types, on purpose
    SvaraSleepStage.awake: SleepType.awake,
    SvaraSleepStage.rem: SleepType.rem,
    SvaraSleepStage.light: SleepType.lightSleep,
    SvaraSleepStage.deep: SleepType.deepSleep,
  };

  List<HeartRateDataInfo> _heartRates(List<SvaraSample> samples) => [
        for (final sample in svaraSorted(samples))
          if (sample.heartRate > 0)
            HeartRateDataInfo.fromJson({
              'startTimeStamp': svaraEpochSeconds(sample.deviceLocalSeconds),
              'heartRate': sample.heartRate,
            })
      ];

  List<CombinedDataDataInfo> _combined(List<SvaraSample> samples) => [
        for (final sample in svaraSorted(samples))
          if (sample.bloodOxygen > 0 ||
              sample.rawHrv > 0 ||
              svaraStress(sample.stress) != null ||
              sample.temperature != null)
            CombinedDataDataInfo.fromJson({
              'startTimeStamp': svaraEpochSeconds(sample.deviceLocalSeconds),
              'bloodOxygen': sample.bloodOxygen,
              'respirationRate': 0,
              'hrv': svaraHrvMillis(sample.rawHrv),
              'cvrr': 0,
              'bloodGlucose': '0',
              'fat': '0',
              'temperature': (sample.temperature ?? 0).toStringAsFixed(1),
            })
              ..stress = svaraStress(sample.stress)
      ];

  /// The ring has no call that erases its history.
  @override
  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType) =>
      _unavailable();

  /// The ring keeps one schedule per metric. All supported ones are set, and
  /// the answer is success only if the ring stored each of them. Those it does
  /// not support are switched off where possible: they would only cost battery.
  @override
  Future<PluginResponse?> setDeviceHealthMonitoringMode(
          {required bool isEnable, required int interval}) =>
      _answer(() async {
        if (_features == null) await _learnFeatures();
        final features = _features;
        final metrics = [
          if (features?.heartRate ?? true) SvaraMonitor.heartRate,
          if (features?.bloodOxygen ?? true) SvaraMonitor.bloodOxygen,
          if (features?.temperature ?? true) SvaraMonitor.temperature,
        ];
        final minutes = interval.clamp(5, 255);
        for (final metric in metrics) {
          final stored = await ring.setMonitoring(metric,
              enabled: isEnable, intervalMinutes: minutes);
          final isStored = stored.enabled == isEnable &&
              (!isEnable || stored.intervalMinutes == minutes);
          if (!isStored) {
            throw SvaraException('notStored',
                'The ring did not keep the ${metric.name} schedule');
          }
        }
        if (metrics.isEmpty) {
          throw const SvaraException('unsupportedOperation', 'No monitoring');
        }
        for (final metric in SvaraMonitor.values) {
          if (metrics.contains(metric)) continue;
          try {
            await ring.setMonitoring(metric,
                enabled: false, intervalMinutes: minutes);
          } on SvaraException {
            // Most rings refuse it: there is nothing to switch off.
          }
        }
      });

  // Live

  static const _measurements = {
    DeviceAppControlMeasureHealthDataType.heartRate: SvaraMeasurement.heartRate,
    DeviceAppControlMeasureHealthDataType.bloodOxygen:
        SvaraMeasurement.bloodOxygen,
    DeviceAppControlMeasureHealthDataType.bodyTemperature:
        SvaraMeasurement.temperature,
    DeviceAppControlMeasureHealthDataType.pressure: SvaraMeasurement.stress,
  };

  // True while the app wants heart rate all the time. The ring has no such
  // mode: one 60-second reading is started after another.
  bool _repeatsHeartRate = false;
  SvaraMeasurement? _measuring;
  Timer? _repeatTimer;
  Timer? _stepTimer;

  @override
  Future<PluginResponse?> appControlMeasureHealthData(
      bool isEnable, DeviceAppControlMeasureHealthDataType type) {
    final kind = _measurements[type];
    if (kind == null) return _unavailable();
    return _answer(() async {
      if (!isEnable) {
        await ring.stopMeasurement(kind);
        return;
      }
      // The ring takes one reading at a time. A repeated heart rate reading
      // makes room and is resumed afterwards.
      if (_repeatsHeartRate && _measuring == SvaraMeasurement.heartRate) {
        if (kind == SvaraMeasurement.heartRate) return;
        await ring.stopMeasurement(SvaraMeasurement.heartRate);
      }
      await _startMeasurement(kind);
    });
  }

  Future<void> _startMeasurement(SvaraMeasurement kind) async {
    _repeatTimer?.cancel();
    _measuring = kind;
    try {
      await ring.startMeasurement(kind);
    } on Object {
      if (_measuring == kind) _measuring = null;
      _scheduleHeartRate(const Duration(seconds: 5));
      rethrow;
    }
  }

  void _scheduleHeartRate(Duration delay) {
    _repeatTimer?.cancel();
    if (!_repeatsHeartRate) return;
    _repeatTimer = Timer(delay, () async {
      if (!_repeatsHeartRate || _measuring != null) return;
      try {
        await _startMeasurement(SvaraMeasurement.heartRate);
      } on SvaraException {
        // Scheduled again by _startMeasurement.
      }
    });
  }

  @override
  Future<PluginResponse?> realTimeDataUpload(
      bool isEnable, DeviceRealTimeDataType dataType) {
    switch (dataType) {
      case DeviceRealTimeDataType.step:
        _stepTimer?.cancel();
        _stepTimer = null;
        if (!isEnable) return _answer(() async {});
        return _answer(() async {
          await _reportSteps();
          // The ring does not announce steps, so today's total is asked for.
          _stepTimer?.cancel();
          _stepTimer = Timer.periodic(
              const Duration(minutes: 1), (_) => _reportStepsQuietly());
        });
      case DeviceRealTimeDataType.heartRate:
        if (!isEnable) {
          final wasMeasuring =
              _repeatsHeartRate && _measuring == SvaraMeasurement.heartRate;
          _repeatsHeartRate = false;
          _repeatTimer?.cancel();
          return _answer(() async {
            if (wasMeasuring) {
              await ring.stopMeasurement(SvaraMeasurement.heartRate);
            }
          });
        }
        if (_repeatsHeartRate) return _answer(() async {});
        _repeatsHeartRate = true;
        return _answer(() async {
          if (_measuring != null) return; // resumed when that one ends
          try {
            await _startMeasurement(SvaraMeasurement.heartRate);
          } on Object {
            _repeatsHeartRate = false;
            _repeatTimer?.cancel();
            rethrow;
          }
        });
      default:
        return _unavailable();
    }
  }

  Future<void> _reportSteps() async {
    final activity = await ring.activity();
    _onEvent?.call({
      NativeEventType.deviceRealStep: {
        'step': activity.steps,
        'distance': activity.distance,
        'calories': activity.calories,
      },
      kReadingTakenAtKey: activity.takenAt.millisecondsSinceEpoch,
    });
  }

  Future<void> _reportStepsQuietly() async {
    try {
      await _reportSteps();
    } on SvaraException {
      // Busy or out of reach; the next minute tries again.
    }
  }

  void _handle(SvaraEvent event) {
    switch (event) {
      case SvaraConnectionEvent():
        if (event.state != SvaraConnection.connected) _forgetConnection();
        final device = event.device;
        _onEvent?.call({
          NativeEventType.bluetoothStateChange: event.state,
          if (device != null) NativeEventType.deviceInfo: _map(device),
        });
      case SvaraReadingEvent():
        // PRANA sends temperature and stress as text with one decimal.
        final (String key, Object value) = switch (event.kind) {
          SvaraMeasurement.heartRate => (
              NativeEventType.deviceRealHeartRate,
              event.value.round()
            ),
          SvaraMeasurement.bloodOxygen => (
              NativeEventType.deviceRealBloodOxygen,
              event.value.round()
            ),
          SvaraMeasurement.temperature => (
              NativeEventType.deviceRealTemperature,
              event.value.toStringAsFixed(1)
            ),
          SvaraMeasurement.stress => (
              NativeEventType.deviceRealPressure,
              event.value.toStringAsFixed(1)
            ),
        };
        _onEvent?.call({
          key: value,
          kReadingTakenAtKey: event.takenAt.millisecondsSinceEpoch,
        });
      case SvaraMeasurementEvent():
        if (event.state != SvaraMeasurementState.measuring) {
          if (_measuring == event.kind) _measuring = null;
          _scheduleHeartRate(event.state == SvaraMeasurementState.failed
              ? const Duration(seconds: 5)
              : const Duration(milliseconds: 500));
        }
        _onEvent?.call({
          NativeEventType.deviceHealthDataMeasureStateChange: {
            'state': switch (event.state) {
              SvaraMeasurementState.stopped => 0,
              SvaraMeasurementState.completed => 1,
              SvaraMeasurementState.failed => 2,
              SvaraMeasurementState.measuring => 3,
            },
            'healthDataType': _measurements.entries
                .firstWhere((entry) => entry.value == event.kind)
                .key
                .index,
          },
        });
      case SvaraPairingEvent():
      case SvaraRecordingCountEvent():
      case SvaraDownloadProgressEvent():
      case SvaraVoiceEvent():
        break; // through RingVoice and RingManager.pairingPrompts
    }
  }

  void _forgetConnection() {
    _history = null;
    _repeatsHeartRate = false;
    _measuring = null;
    _repeatTimer?.cancel();
    _stepTimer?.cancel();
    _stepTimer = null;
  }

  // Not on this ring

  @override
  Future<PluginResponse?> findDevice(
          {required int remindCount, required int remindInterval}) =>
      _unavailable();

  @override
  Future<PluginResponse?> appControlSport(DeviceSportState state, int type) =>
      _unavailable();

  @override
  Future<PluginResponse?> startECGMeasurement() => _unavailable();

  @override
  Future<PluginResponse?> stopECGMeasurement() => _unavailable();

  @override
  Future<PluginResponse<DeviceECGResult>?> getECGResult() async => null;

  Future<PluginResponse?> _unavailable() async =>
      PluginResponse(PluginState.unavailable, '');

  Future<PluginResponse?> _answer(Future<void> Function() action) async {
    try {
      await action();
      return PluginResponse(PluginState.succeed, '');
    } on SvaraException catch (error) {
      return PluginResponse(_stateOf(error), error.message);
    }
  }

  int _stateOf(SvaraException error) =>
      error.isUnsupported ? PluginState.unavailable : PluginState.failed;
}

/// Answers true for the listed keys and false for every other one, which is
/// what `DeviceFeature.fromJson` needs for features this ring does not have.
class _Flags extends MapBase<String, bool> {
  _Flags(this._enabled);
  final Set<String> _enabled;

  @override
  bool operator [](Object? key) => _enabled.contains(key);

  @override
  Iterable<String> get keys => _enabled;

  @override
  void operator []=(String key, bool value) => throw UnsupportedError('');

  @override
  void clear() => throw UnsupportedError('');

  @override
  bool? remove(Object? key) => throw UnsupportedError('');
}

class _SvaraBasicInfo extends DeviceBasicInfo {
  _SvaraBasicInfo(SvaraSummary summary)
      : _firmware = summary.firmwareVersion,
        super.fromJson({
          'deviceID': 0, // the ring has none
          'deviceType': DeviceType.ring.index,
          // Android's ring SDK does not say whether the ring is charging.
          'batteryStatus': (summary.charging == true
                  ? DeviceBatteryState.charging
                  : DeviceBatteryState.normal)
              .index,
          'batteryPower': summary.batteryPercent,
          'firmwareMajorVersion': _part(summary.firmwareVersion, 0),
          'firmwareSubVersion': _part(summary.firmwareVersion, 1),
        });

  final String _firmware;

  /// The ring's own version text; it can have more than two parts.
  @override
  String get firmwareVersion =>
      _firmware.isEmpty ? super.firmwareVersion : _firmware;

  static int _part(String version, int index) {
    final parts = version.replaceFirst(RegExp('^[vV]'), '').split('.');
    return index < parts.length ? int.tryParse(parts[index]) ?? 0 : 0;
  }
}
