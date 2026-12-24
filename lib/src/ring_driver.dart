import '../yc_product_plugin_data_type.dart';
import 'ring_models.dart';

/// What the ring manager needs from a kind of ring.
///
/// The methods have the names, arguments and results of `YcProductPlugin`, so
/// that PRANA passes straight through and other rings answer in the same
/// formats. A driver answers `PluginState.unavailable` for what its ring cannot
/// do; it never makes a value up.
abstract class RingDriver {
  RingKind get kind;
  RingCapabilities get capabilities;

  /// How many Bluetooth scans [scanDevice] starts on Android.
  int get scanStarts;

  bool get isStarted;

  /// Starts this ring's SDK and sends its events to [onEvent].
  Future<void> start(void Function(dynamic event) onEvent,
      {required bool isLogEnable});

  /// Disconnects and stops this ring's SDK completely. Never throws.
  Future<void> shutDown();

  Future<List<BluetoothDevice>?> scanDevice({required int time});
  Future<void> stopScanDevice();
  Future<bool?> connectDevice(BluetoothDevice device);
  Future<bool> reconnect(SavedRing ring);
  Future<bool?> disconnectDevice();
  Future<RingUnpairResult> unpair();
  Future<int?> getBluetoothState();

  Future<DeviceFeature?> getDeviceFeature();
  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo();
  Future<PluginResponse<String>?> queryDeviceMacAddress();
  Future<PluginResponse<List>?> queryDeviceHealthData(int healthDataType);
  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType);
  Future<PluginResponse?> setDeviceHealthMonitoringMode(
      {required bool isEnable, required int interval});
  Future<PluginResponse?> findDevice(
      {required int remindCount, required int remindInterval});
  Future<PluginResponse?> restoreFactorySettings();

  Future<PluginResponse?> appControlMeasureHealthData(
      bool isEnable, DeviceAppControlMeasureHealthDataType healthDataType);
  Future<PluginResponse?> realTimeDataUpload(
      bool isEnable, DeviceRealTimeDataType dataType);
  Future<PluginResponse?> appControlSport(DeviceSportState state, int type);
  Future<PluginResponse?> startECGMeasurement();
  Future<PluginResponse?> stopECGMeasurement();
  Future<PluginResponse<DeviceECGResult>?> getECGResult();
}
