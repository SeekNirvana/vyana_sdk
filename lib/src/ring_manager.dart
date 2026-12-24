import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:vyana_svara/vyana_svara.dart';

import '../yc_product_plugin.dart';
import 'prana_driver.dart';
import 'ring_driver.dart';
import 'ring_models.dart';
import 'ring_voice.dart';
import 'scan_budget.dart';
import 'svara_driver.dart';

/// The one entry point for an app that supports every kind of ring.
///
/// It keeps one ring active at a time. While a ring is paired only that ring's
/// SDK exists; the other one is shut down completely before a switch. With no
/// ring paired, [scanDevice] looks for all kinds.
///
/// The data and command methods have the names, arguments and results of
/// `VyanaSdk`, so `VyanaSdk()` can be replaced by `RingManager()`. Existing
/// code that uses `VyanaSdk` directly keeps working with PRANA rings, but must
/// not run while a SVARA ring is paired.
class RingManager {
  factory RingManager() => _instance;

  static final RingManager _instance = RingManager._(
    prana: PranaDriver(),
    svara: kSvaraRingEnabled ? SvaraDriver() : null,
    budget: ScanBudget(),
    limitsScans: Platform.isAndroid,
  );

  RingManager._({
    required RingDriver prana,
    required SvaraDriver? svara,
    required ScanBudget budget,
    required bool limitsScans,
  })  : _prana = prana,
        _svara = svara,
        _budget = budget,
        _limitsScans = limitsScans;

  /// A manager of its own, for tests. A null [svara] is SVARA switched off.
  @visibleForTesting
  RingManager.forTest({
    RingDriver? prana,
    SvaraDriver? svara,
    ScanBudget? budget,
    bool limitsScans = false,
  }) : this._(
          prana: prana ?? PranaDriver(),
          svara: svara,
          budget: budget ?? ScanBudget(),
          limitsScans: limitsScans,
        );

  final RingDriver _prana;
  final SvaraDriver? _svara;
  final ScanBudget _budget;
  final bool _limitsScans;

  final _readings = StreamController<RingReading>.broadcast();
  void Function(dynamic event)? _onData;
  bool _isLogEnable = false;

  /// The kind of the paired ring, or null when none is paired.
  RingKind? get pairedKind => _pairedKind;
  RingKind? _pairedKind;

  // The kind a connect is being tried for. It counts as the current ring from
  // then on: the app may react to "connected" before the connect call returns.
  RingKind? _connectingKind;

  RingKind? get _currentKind => _connectingKind ?? _pairedKind;

  /// The kinds this build can pair.
  List<RingKind> get availableKinds =>
      [RingKind.prana, if (_svara != null) RingKind.svara];

  /// What the paired ring can do; nothing when none is paired.
  RingCapabilities get capabilities {
    final kind = _currentKind;
    if (kind == null) return RingCapabilities.none;
    return _driver(kind)?.capabilities ?? RingCapabilities.none;
  }

  /// Hold-to-talk and ring recordings; null when the paired ring has no
  /// microphone or no ring is paired.
  RingVoice? get voice => _currentKind == RingKind.svara ? _voice : null;
  late final RingVoice? _voice = _makeVoice(_svara);

  static RingVoice? _makeVoice(SvaraDriver? svara) =>
      svara == null ? null : RingVoice(svara.ring);

  String get sdkVersion => kVyanaSdkVersion;

  RingDriver? _driver(RingKind kind) =>
      kind == RingKind.svara ? _svara : _prana;

  RingDriver get _active => _driver(_currentKind ?? RingKind.prana) ?? _prana;

  // Starting

  /// Starts the SDK. Call once at launch, before anything else.
  ///
  /// Pass the ring the app has saved, if any; only its kind is started, and
  /// this does not connect to it (see [reconnect]). Without one the PRANA SDK
  /// starts, as in earlier versions, and SVARA waits for a scan.
  ///
  /// If the saved ring is a SVARA and this build has SVARA switched off, the
  /// manager behaves as if no ring were paired.
  Future<void> initialize(
      {SavedRing? savedRing, bool isLogEnable = false}) async {
    _isLogEnable = isLogEnable;
    final kind = savedRing?.kind;
    _pairedKind = kind == null || _driver(kind) == null ? null : kind;
    try {
      await _use(_pairedKind ?? RingKind.prana);
    } on SvaraException catch (error) {
      // Bluetooth may not be allowed yet; reconnect starts it again.
      debugPrint('SVARA did not start: $error');
    }
  }

  /// Receives every ring event, in the format of `VyanaSdk.onListening`. SVARA
  /// readings also carry [kReadingTakenAtKey]. One listener at a time.
  void onListening(void Function(dynamic event) onData) => _onData = onData;

  void cancelListening() => _onData = null;

  /// Live readings of any ring, each with its time.
  Stream<RingReading> get readings => _readings.stream;

  /// Android asks the user to pair a SVARA ring in system Bluetooth right after
  /// connecting. Explain the prompt when `requested` arrives. After `refused`
  /// the ring stays connected and can ask again the next time it connects.
  Stream<SvaraPairing> get pairingPrompts =>
      _svara?.ring.events
          .where((event) => event is SvaraPairingEvent)
          .map((event) => (event as SvaraPairingEvent).state) ??
      const Stream.empty();

  // Starting and stopping SDKs happens one step at a time.
  Future<void> _lifecycle = Future.value();

  Future<T> _inOrder<T>(Future<T> Function() step) {
    final result = _lifecycle.then((_) => step());
    _lifecycle = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Makes [kind] the only ring SDK that is running.
  Future<void> _use(RingKind kind) => _inOrder(() async {
        for (final other in RingKind.values) {
          if (other != kind) await _driver(other)?.shutDown();
        }
        await _start(kind);
      });

  Future<void> _start(RingKind kind) async => _driver(kind)
      ?.start((event) => _receive(kind, event), isLogEnable: _isLogEnable);

  void _receive(RingKind kind, dynamic event) {
    // With no ring paired both SDKs may be scanning. PRANA then reports
    // Bluetooth, as it always has; two reports would contradict each other.
    if (kind != (_currentKind ?? RingKind.prana)) return;
    _onData?.call(event);
    if (event is Map) readingsIn(kind, event).forEach(_readings.add);
  }

  // Finding and pairing

  /// How long a [scanDevice] started now would wait before scanning. Android
  /// allows an app five scan starts in 30 seconds; only a scan for all kinds
  /// can reach that and has to wait.
  Duration get scanDelay {
    if (!_limitsScans || !_scansAllKinds) return Duration.zero;
    return _budget.delayFor(_prana.scanStarts + _svara!.scanStarts);
  }

  bool get _scansAllKinds => _currentKind == null && _svara != null;

  /// Scans for [time] seconds and returns the rings found.
  ///
  /// With a ring paired this looks for its kind only. Otherwise it looks for
  /// all kinds, after waiting [scanDelay], and lists each ring once.
  Future<List<DiscoveredRing>> scanDevice({int time = 6}) async {
    if (!_scansAllKinds) {
      final driver = _active;
      _budget.record(driver.scanStarts);
      return _found(driver, await driver.scanDevice(time: time));
    }

    final wait = scanDelay;
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    await _inOrder(() async {
      // A ring may have been paired while this was waiting its turn.
      if (_currentKind != null) return;
      await _start(RingKind.prana);
      try {
        await _start(RingKind.svara);
      } on Object catch (error) {
        debugPrint('SVARA scan not available: $error');
      }
    });
    if (_currentKind != null) return const [];

    final drivers = [_svara!, _prana].where((driver) => driver.isStarted);
    final lists = await Future.wait([
      for (final driver in drivers) _scanOne(driver, time),
    ]);
    return mergeRings(lists);
  }

  Future<List<DiscoveredRing>> _scanOne(RingDriver driver, int time) async {
    _budget.record(driver.scanStarts);
    try {
      return _found(driver, await driver.scanDevice(time: time));
    } on Object catch (error) {
      // One kind that cannot scan must not hide the other.
      debugPrint('${driver.kind.displayName} scan failed: $error');
      return const [];
    }
  }

  List<DiscoveredRing> _found(
          RingDriver driver, List<BluetoothDevice>? devices) =>
      [
        for (final device in devices ?? const <BluetoothDevice>[])
          device is DiscoveredRing
              ? device
              : DiscoveredRing.fromDevice(driver.kind, device)
      ];

  Future<void> stopScanDevice() async {
    for (final kind in RingKind.values) {
      final driver = _driver(kind);
      if (driver != null && driver.isStarted) await driver.stopScanDevice();
    }
  }

  /// Connects to a ring from the latest [scanDevice] and makes it the paired
  /// ring. The other kind's SDK is shut down first.
  ///
  /// False means it did not connect; if no ring was paired before, none is now.
  Future<bool> connectDevice(BluetoothDevice device) {
    final kind =
        device is DiscoveredRing ? device.kind : _pairedKind ?? RingKind.prana;
    return _connect(
        kind, (driver) async => await driver.connectDevice(device) == true);
  }

  /// Connects to the saved [ring] and makes it the paired ring.
  ///
  /// PRANA rings connect directly, without a scan. A SVARA ring is looked for
  /// by its own SDK for up to 20 seconds. If this returns false for a PRANA
  /// ring, fall back to [scanDevice] and [connectDevice].
  Future<bool> reconnect(SavedRing ring) async {
    if (_driver(ring.kind) == null) return false;
    _pairedKind = ring.kind;
    return _connect(ring.kind, (driver) {
      // PRANA connects directly; only SVARA's SDK scans for its ring.
      if (driver.kind == RingKind.svara) _budget.record(driver.scanStarts);
      return driver.reconnect(ring);
    });
  }

  Future<bool> _connect(
      RingKind kind, Future<bool> Function(RingDriver driver) connect) async {
    final driver = _driver(kind);
    if (driver == null) return false;
    _connectingKind = kind;
    var connected = false;
    try {
      await _use(kind);
      connected = await connect(driver);
      if (connected) _pairedKind = kind;
      return connected;
    } on SvaraException catch (error) {
      debugPrint('SVARA did not start: $error');
      return false;
    } finally {
      _connectingKind = null;
      // After a failed try for another kind, go back to where it started.
      if (!connected && _pairedKind != kind) {
        await _use(_pairedKind ?? RingKind.prana);
      }
    }
  }

  Future<bool?> disconnectDevice() => _active.disconnectDevice();

  /// Ends the pairing and goes back to "no ring paired".
  ///
  /// If [RingUnpairResult.unpaired] is false the ring did not answer and is
  /// still paired. To remove it anyway, call [forget].
  Future<RingUnpairResult> unpair() async {
    final result = await _active.unpair();
    if (result.unpaired) await forget();
    return result;
  }

  /// Goes back to "no ring paired" without the ring's cooperation, for a ring
  /// that is lost or broken.
  Future<void> forget() async {
    _pairedKind = null;
    await _use(RingKind.prana);
  }

  /// A `BluetoothState` value, from the paired ring's SDK only.
  Future<int?> getBluetoothState() => _active.getBluetoothState();

  // Data and commands, as in VyanaSdk

  Future<DeviceFeature?> getDeviceFeature() => _active.getDeviceFeature();

  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo() =>
      _active.queryDeviceBasicInfo();

  /// The connected ring's own address, the same on every phone.
  Future<PluginResponse<String>?> queryDeviceMacAddress() =>
      _active.queryDeviceMacAddress();

  /// [healthDataType] is a `HealthDataType`. For SVARA, call it for every type
  /// a sync needs one after another; they share one transfer.
  Future<PluginResponse<List>?> queryDeviceHealthData(int healthDataType) =>
      _active.queryDeviceHealthData(healthDataType);

  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType) =>
      _active.deleteDeviceHealthData(healthDataType);

  Future<PluginResponse?> setDeviceHealthMonitoringMode(
          {bool isEnable = true, int interval = 60}) =>
      _active.setDeviceHealthMonitoringMode(
          isEnable: isEnable, interval: interval);

  Future<PluginResponse?> findDevice(
          {int remindCount = 5, int remindInterval = 1}) =>
      _active.findDevice(
          remindCount: remindCount, remindInterval: remindInterval);

  Future<PluginResponse?> restoreFactorySettings() =>
      _active.restoreFactorySettings();

  Future<PluginResponse?> appControlMeasureHealthData(bool isEnable,
          DeviceAppControlMeasureHealthDataType healthDataType) =>
      _active.appControlMeasureHealthData(isEnable, healthDataType);

  /// For SVARA, [DeviceRealTimeDataType.heartRate] starts 60-second readings
  /// one after another until it is turned off, and
  /// [DeviceRealTimeDataType.step] asks for today's total every minute.
  Future<PluginResponse?> realTimeDataUpload(bool isEnable,
          {DeviceRealTimeDataType dataType = DeviceRealTimeDataType.step}) =>
      _active.realTimeDataUpload(isEnable, dataType);

  Future<PluginResponse?> appControlSport(
          DeviceSportState state, int sportType) =>
      _active.appControlSport(state, sportType);

  Future<PluginResponse?> startECGMeasurement() =>
      _active.startECGMeasurement();

  Future<PluginResponse?> stopECGMeasurement() => _active.stopECGMeasurement();

  Future<PluginResponse<DeviceECGResult>?> getECGResult() =>
      _active.getECGResult();
}

/// Joins the lists of several scans into one, in order. A ring that is in more
/// than one list keeps the kind of the first, so the more certain list comes
/// first: SVARA rings carry their maker's own mark, while PRANA's check looks
/// for short codes anywhere in the broadcast and can match by chance.
List<DiscoveredRing> mergeRings(Iterable<List<DiscoveredRing>> lists) {
  final merged = <DiscoveredRing>[];
  final seen = <String>{};
  for (final list in lists) {
    for (final ring in list) {
      final keys = {ring.macAddress, ring.deviceIdentifier}
          .map((key) => key.trim().toUpperCase())
          .where((key) => key.isNotEmpty)
          .toSet();
      if (keys.any(seen.contains)) continue;
      seen.addAll(keys);
      merged.add(ring);
    }
  }
  return merged;
}

/// The live readings in one ring event.
Iterable<RingReading> readingsIn(
    RingKind ring, Map<dynamic, dynamic> event) sync* {
  final takenAt = event[kReadingTakenAtKey];
  final time = takenAt is int
      ? DateTime.fromMillisecondsSinceEpoch(takenAt)
      : DateTime.now();
  const keys = {
    NativeEventType.deviceRealHeartRate: RingReadingKind.heartRate,
    NativeEventType.deviceRealBloodOxygen: RingReadingKind.bloodOxygen,
    NativeEventType.deviceRealTemperature: RingReadingKind.temperature,
    NativeEventType.deviceRealPressure: RingReadingKind.stress,
    NativeEventType.deviceRealHRV: RingReadingKind.hrv,
  };
  for (final MapEntry(:key, value: kind) in keys.entries) {
    final raw = event[key];
    final value = raw is num
        ? raw.toDouble()
        : raw is String
            ? double.tryParse(raw)
            : null;
    if (value != null && value > 0) {
      yield RingReading(ring: ring, kind: kind, value: value, takenAt: time);
    }
  }
}
