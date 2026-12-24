import 'package:flutter_test/flutter_test.dart';
import 'package:vyana_sdk/vyana_sdk.dart';
import 'package:vyana_sdk/yc_product_plugin_method_channel.dart';

import 'support/prana_calls.dart';

/// Records what the PRANA API sends to the native side, so that work on other
/// rings can prove PRANA is unchanged. See [pranaFlows].
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sdk = VyanaSdk();
  final native = PranaNative();
  final ring = BluetoothDevice.formJson(pranaScanResult);

  setUp(() {
    native.take();
    native.install();
  });
  tearDown(() {
    sdk.cancelListening();
    native.remove();
  });

  test('start', () async {
    await sdk.initPlugin(isReconnectEnable: true, isLogEnable: true);
    expectCalls(native.take(), pranaFlows['start']!);
  });

  test('scan', () async {
    final found = await sdk.scanDevice(time: 6);
    await sdk.stopScanDevice();
    expect(found!.single.macAddress, 'AA:BB:CC:DD:EE:01');
    expectCalls(native.take(), pranaFlows['scan']!);
  });

  test('connect', () async {
    expect(await sdk.connectDevice(ring), isTrue);
    expect(await sdk.getBluetoothState(), BluetoothState.connected);
    expectCalls(native.take(), pranaFlows['connect']!);
  });

  test('a connected event queries the ring once', () async {
    final events = <dynamic>[];
    sdk.onListening(events.add);
    await pumpEventQueue();
    native.emit({
      NativeEventType.bluetoothStateChange: BluetoothState.connected,
      NativeEventType.deviceInfo: pranaScanResult,
    });
    await pumpEventQueue();
    expect(events, hasLength(1));
    expect(native.take().map((call) => call.$1), [
      'clearQueue',
      'getDeviceFeature',
      'queryDeviceMCU',
      'queryDeviceModel'
    ]);
  });

  test('sync', () async {
    await sdk.queryDeviceBasicInfo();
    await sdk.getDeviceFeature();
    for (final type in [
      HealthDataType.step,
      HealthDataType.sleep,
      HealthDataType.heartRate,
      HealthDataType.bloodPressure,
      HealthDataType.combinedData,
      HealthDataType.invasiveComprehensiveData,
      HealthDataType.sportHistoryData,
    ]) {
      await sdk.queryDeviceHealthData(type);
    }
    await sdk.setDeviceHealthMonitoringMode(isEnable: true, interval: 30);
    await sdk.deleteDeviceHealthData(HealthDataType.step);
    expectCalls(native.take(), pranaFlows['sync']!);
  });

  test('measure', () async {
    const heartRate = DeviceAppControlMeasureHealthDataType.heartRate;
    await sdk.appControlMeasureHealthData(true, heartRate);
    await sdk.appControlMeasureHealthData(false, heartRate);
    await sdk.realTimeDataUpload(true);
    await sdk.appControlSport(DeviceSportState.start, 1);
    expectCalls(native.take(), pranaFlows['measure']!);
  });

  test('ecg', () async {
    await sdk.startECGMeasurement();
    await sdk.stopECGMeasurement();
    await sdk.getECGResult();
    expectCalls(native.take(), pranaFlows['ecg']!);
  });

  test('find and factory reset', () async {
    await sdk.findDevice();
    await sdk.restoreFactorySettings();
    expectCalls(native.take(), pranaFlows['device']!);
  });

  test('unpair', () async {
    expect(await sdk.disconnectDevice(), isTrue);
    await sdk.resetBond();
    expectCalls(native.take(), pranaFlows['unpair']!);
  });

  group('reconnect to a saved ring', () {
    const mac = 'AA:BB:CC:DD:EE:01';
    const uuid = '0A1B2C3D-0000-4000-8000-000000000001';

    // The test host is not Android, so this goes through the iOS branch.
    test('sends one call with the saved identifier', () async {
      expect(await sdk.reconnectDevice(deviceIdentifier: uuid, macAddress: mac),
          isTrue);
      expectCalls(native.take(), [('reconnectDevice', uuid)]);
    });

    test('reports failure as false', () async {
      native.answers['reconnectDevice'] = false;
      expect(await sdk.reconnectDevice(deviceIdentifier: uuid), isFalse);
      native.answers['reconnectDevice'] = true;
    });

    test('is false without a native call when nothing usable was saved',
        () async {
      expect(await sdk.reconnectDevice(deviceIdentifier: ' '), isFalse);
      expect(native.take(), isEmpty);
    });

    test('Android uses the MAC address, iOS the identifier', () {
      String? pick(bool android, String? id, String? mac) =>
          MethodChannelYcProductPlugin.reconnectAddress(
              deviceIdentifier: id, macAddress: mac, isAndroid: android);
      expect(pick(true, uuid, mac), mac);
      expect(pick(true, mac, ''), mac);
      expect(pick(true, uuid, null), isNull);
      expect(pick(false, uuid, mac), uuid);
      expect(pick(false, null, mac), isNull);
    });
  });
}
