import '../yc_product_plugin_data_type.dart';

/// Turns SVARA support on or off for the whole SDK. With it off, the ring
/// manager offers PRANA rings only and never creates the SVARA ring SDK.
///
/// To build an app without it: `--dart-define=VYANA_SVARA=false`.
const bool kSvaraRingEnabled =
    bool.fromEnvironment('VYANA_SVARA', defaultValue: true);

/// This SDK's version.
const String kVyanaSdkVersion = '3.0.0';

/// The kinds of ring this SDK can use.
enum RingKind {
  prana('PRANA'),
  svara('SVARA');

  const RingKind(this.displayName);

  /// The name to show to the user. The only place the ring names are written.
  final String displayName;

  /// Reads a saved kind. Rings saved before 3.0 have none, and they are all
  /// PRANA rings.
  static RingKind fromSaved(Object? saved) =>
      saved == RingKind.svara.name ? RingKind.svara : RingKind.prana;
}

/// A ring found by a scan.
class DiscoveredRing extends BluetoothDevice {
  DiscoveredRing.fromMap(this.kind, super.map) : super.formJson();

  DiscoveredRing.fromDevice(RingKind kind, BluetoothDevice device)
      : this.fromMap(kind, {
          'macAddress': device.macAddress,
          'deviceIdentifier': device.deviceIdentifier,
          'name': device.name,
          'rssiValue': device.rssiValue,
          'firmwareVersion': device.firmwareVersion,
          'deviceSize': device.deviceSize,
          'deviceColor': device.deviceColor,
          'imageIndex': device.imageIndex,
        });

  final RingKind kind;

  /// What to save when this ring is paired.
  SavedRing toSaved() => SavedRing(
        kind: kind,
        deviceIdentifier: deviceIdentifier,
        macAddress: macAddress,
        name: name,
      );
}

/// A paired ring as the app keeps it.
class SavedRing {
  const SavedRing({
    required this.kind,
    required this.deviceIdentifier,
    this.macAddress = '',
    this.name = '',
  });

  /// The key of the ring's kind in [toJson].
  static const String kindKey = 'ringKind';

  final RingKind kind;

  /// The MAC address on Android, the CoreBluetooth identifier on iOS.
  final String deviceIdentifier;

  /// May be empty on iOS.
  final String macAddress;
  final String name;

  /// Reads [toJson], and also what apps saved before 3.0: a map with
  /// `macAddress` (or `address`) and `deviceIdentifier`, and no kind. A kind
  /// under the plain key `kind` is read as well.
  factory SavedRing.fromJson(Map<dynamic, dynamic> json) {
    String text(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      return '';
    }

    final mac = text(const ['macAddress', 'address']);
    final identifier = text(const ['deviceIdentifier']);
    return SavedRing(
      kind: RingKind.fromSaved(json[kindKey] ?? json['kind']),
      deviceIdentifier: identifier.isEmpty ? mac : identifier,
      macAddress: mac,
      name: text(const ['name']),
    );
  }

  Map<String, Object?> toJson() => {
        kindKey: kind.name,
        'deviceIdentifier': deviceIdentifier,
        'macAddress': macAddress,
        'name': name,
      };
}

/// What a ring can do. For screens to decide what to show.
///
/// These are properties of the kind of ring, narrowed by what a connected
/// SVARA ring reports. For PRANA, models differ in details that only
/// `getDeviceFeature` knows.
class RingCapabilities {
  const RingCapabilities({
    this.heartRate = false,
    this.bloodOxygen = false,
    this.temperature = false,
    this.stress = false,
    this.hrvHistory = false,
    this.hrvOnDemand = false,
    this.bloodPressure = false,
    this.bloodGlucose = false,
    this.ecg = false,
    this.steps = false,
    this.sleep = false,
    this.sportMode = false,
    this.continuousHeartRate = false,
    this.findRing = false,
    this.renameOnRing = false,
    this.factoryReset = false,
    this.deleteHistory = false,
    this.holdToTalk = false,
    this.ringRecordings = false,
  });

  /// No ring paired.
  static const RingCapabilities none = RingCapabilities();

  static const RingCapabilities prana = RingCapabilities(
    heartRate: true,
    bloodOxygen: true,
    temperature: true,
    stress: true,
    hrvHistory: true,
    hrvOnDemand: true,
    bloodPressure: true,
    bloodGlucose: true,
    ecg: true,
    steps: true,
    sleep: true,
    sportMode: true,
    continuousHeartRate: true,
    findRing: true,
    renameOnRing: true,
    factoryReset: true,
    deleteHistory: true,
  );

  static const RingCapabilities svara = RingCapabilities(
    heartRate: true,
    bloodOxygen: true,
    temperature: true,
    stress: true,
    hrvHistory: true,
    steps: true,
    sleep: true,
    factoryReset: true,
    holdToTalk: true,
    ringRecordings: true,
  );

  static RingCapabilities of(RingKind kind) =>
      kind == RingKind.svara ? svara : prana;

  final bool heartRate;
  final bool bloodOxygen;
  final bool temperature;
  final bool stress;
  final bool hrvHistory;
  final bool hrvOnDemand;
  final bool bloodPressure;
  final bool bloodGlucose;
  final bool ecg;
  final bool steps;
  final bool sleep;
  final bool sportMode;

  /// The ring streams heart rate. Without it, live heart rate comes from
  /// readings started one after another.
  final bool continuousHeartRate;
  final bool findRing;

  /// The ring stores its own name. Without it, keep the name in the app.
  final bool renameOnRing;
  final bool factoryReset;
  final bool deleteHistory;
  final bool holdToTalk;
  final bool ringRecordings;
}

enum RingReadingKind { heartRate, bloodOxygen, temperature, stress, hrv }

/// One live reading.
class RingReading {
  const RingReading({
    required this.ring,
    required this.kind,
    required this.value,
    required this.takenAt,
  });

  final RingKind ring;
  final RingReadingKind kind;

  /// Beats per minute, percent, degrees Celsius, stress index, or
  /// milliseconds of HRV.
  final double value;

  /// When the ring took it (SVARA) or when it arrived (PRANA, which streams
  /// without a time). A reading is a measurement of this moment only: do not
  /// store it again as if it were newer.
  final DateTime takenAt;
}

class RingUnpairResult {
  const RingUnpairResult(
      {required this.unpaired, this.manualStepNeeded = false});

  final bool unpaired;

  /// The phone still has the ring in its Bluetooth settings. Ask the user to
  /// open them and forget the ring, or it cannot be paired cleanly again.
  final bool manualStepNeeded;
}
