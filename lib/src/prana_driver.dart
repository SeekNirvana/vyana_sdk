import 'dart:io';

import '../yc_product_plugin.dart';
import 'ring_driver.dart';
import 'ring_models.dart';

/// PRANA rings: every call goes to the existing plugin unchanged.
class PranaDriver implements RingDriver {
  final YcProductPlugin _plugin = YcProductPlugin();

  // The native SDK is set up once per process. Setting it up a second time is
  // not known to be safe, so coming back to PRANA only turns reconnecting on.
  bool _isInitialized = false;
  bool _isStarted = false;

  @override
  RingKind get kind => RingKind.prana;

  @override
  RingCapabilities get capabilities => RingCapabilities.prana;

  @override
  int get scanStarts => 2;

  @override
  bool get isStarted => _isStarted;

  @override
  Future<void> start(void Function(dynamic event) onEvent,
      {required bool isLogEnable}) async {
    if (_isStarted) return;
    if (_isInitialized) {
      await _plugin.setReconnectEnabled(isReconnectEnable: true);
    } else {
      await _plugin.initPlugin(
          isReconnectEnable: true, isLogEnable: isLogEnable);
      _isInitialized = true;
    }
    _plugin.onListening(onEvent);
    _isStarted = true;
  }

  @override
  Future<void> shutDown() async {
    if (!_isStarted) return;
    _isStarted = false;
    _plugin.cancelListening();
    // Reconnecting first, so that the disconnect is not undone.
    await _quietly(_plugin.setReconnectEnabled(isReconnectEnable: false));
    await _quietly(_plugin.stopScanDevice());
    final state = await _quietly(_plugin.getBluetoothState());
    // Android also has to give up a connection that is still being made. On iOS
    // the SDK does not answer when there is nothing to disconnect.
    if (state == BluetoothState.connected || Platform.isAndroid) {
      await _quietly(_plugin.disconnectDevice());
    }
  }

  // Shutting down must reach its end even if one step fails or never answers.
  Future<T?> _quietly<T>(Future<T?> step) => step
      .timeout(const Duration(seconds: 5))
      .then<T?>((value) => value, onError: (Object _) => null);

  @override
  Future<List<BluetoothDevice>?> scanDevice({required int time}) =>
      _plugin.scanDevice(time: time);

  @override
  Future<void> stopScanDevice() => _plugin.stopScanDevice();

  @override
  Future<bool?> connectDevice(BluetoothDevice device) =>
      _plugin.connectDevice(device);

  @override
  Future<bool> reconnect(SavedRing ring) => _plugin.reconnectDevice(
      deviceIdentifier: ring.deviceIdentifier, macAddress: ring.macAddress);

  @override
  Future<bool?> disconnectDevice() => _plugin.disconnectDevice();

  @override
  Future<RingUnpairResult> unpair() async {
    if (await _plugin.getBluetoothState() == BluetoothState.connected) {
      if (await _plugin.disconnectDevice() != true) {
        return const RingUnpairResult(unpaired: false);
      }
    }
    await _plugin.resetBond();
    return const RingUnpairResult(unpaired: true);
  }

  @override
  Future<int?> getBluetoothState() => _plugin.getBluetoothState();

  @override
  Future<DeviceFeature?> getDeviceFeature() => _plugin.getDeviceFeature();

  @override
  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo() =>
      _plugin.queryDeviceBasicInfo();

  @override
  Future<PluginResponse<String>?> queryDeviceMacAddress() =>
      _plugin.queryDeviceMacAddress();

  @override
  Future<PluginResponse<List>?> queryDeviceHealthData(int healthDataType) =>
      _plugin.queryDeviceHealthData(healthDataType);

  @override
  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType) =>
      _plugin.deleteDeviceHealthData(healthDataType);

  @override
  Future<PluginResponse?> setDeviceHealthMonitoringMode(
          {required bool isEnable, required int interval}) =>
      _plugin.setDeviceHealthMonitoringMode(
          isEnable: isEnable, interval: interval);

  @override
  Future<PluginResponse?> findDevice(
          {required int remindCount, required int remindInterval}) =>
      _plugin.findDevice(
          remindCount: remindCount, remindInterval: remindInterval);

  @override
  Future<PluginResponse?> restoreFactorySettings() =>
      _plugin.restoreFactorySettings();

  @override
  Future<PluginResponse?> appControlMeasureHealthData(
          bool isEnable, DeviceAppControlMeasureHealthDataType type) =>
      _plugin.appControlMeasureHealthData(isEnable, type);

  @override
  Future<PluginResponse?> realTimeDataUpload(
          bool isEnable, DeviceRealTimeDataType dataType) =>
      _plugin.realTimeDataUpload(isEnable, dataType: dataType);

  @override
  Future<PluginResponse?> appControlSport(DeviceSportState state, int type) =>
      _plugin.appControlSport(state, type);

  @override
  Future<PluginResponse?> startECGMeasurement() =>
      _plugin.startECGMeasurement();

  @override
  Future<PluginResponse?> stopECGMeasurement() => _plugin.stopECGMeasurement();

  @override
  Future<PluginResponse<DeviceECGResult>?> getECGResult() =>
      _plugin.getECGResult();
}
