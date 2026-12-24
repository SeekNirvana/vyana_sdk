import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyana_sdk/yc_product_plugin_data_type.dart';

/// One call that reached PRANA's native side.
typedef NativeCall = (String method, Object? arguments);

const pranaChannel =
    MethodChannel('ycaviation.com/yc_product_plugin_method_channel');
const pranaEventChannel =
    EventChannel('ycaviation.com/yc_product_plugin_event_channel');

const pranaScanResult = <String, Object?>{
  'name': 'PRANA 1A2B',
  'macAddress': 'AA:BB:CC:DD:EE:01',
  'deviceIdentifier': 'AA:BB:CC:DD:EE:01',
  'rssiValue': -50,
};

/// What each PRANA flow sends to the native side in 0.2.9, call by call.
/// The ring manager must produce exactly the same lists. If one of these has to
/// change, PRANA behaviour is changing: check it on a ring first.
///
/// `resetBond` and `exitScanDevice` are sent on Android only, so on the test
/// host the unpair flow shows the disconnect alone.
const pranaFlows = <String, List<NativeCall>>{
  'start': [
    ('initPlugin', [true, true]),
  ],
  'scan': [
    ('scanDevice', 6),
    ('stopScanDevice', null),
  ],
  'connect': [
    ('connectDevice', 'AA:BB:CC:DD:EE:01'),
    ('getBluetoothState', null),
  ],
  'sync': [
    ('queryDeviceBasicInfo', null),
    ('getDeviceFeature', null),
    ('queryDeviceHealthData', HealthDataType.step),
    ('queryDeviceHealthData', HealthDataType.sleep),
    ('queryDeviceHealthData', HealthDataType.heartRate),
    ('queryDeviceHealthData', HealthDataType.bloodPressure),
    ('queryDeviceHealthData', HealthDataType.combinedData),
    ('queryDeviceHealthData', HealthDataType.invasiveComprehensiveData),
    ('queryDeviceHealthData', HealthDataType.sportHistoryData),
    ('setDeviceHealthMonitoringMode', [1, 30]),
    ('deleteDeviceHealthData', HealthDataType.step),
  ],
  'measure': [
    ('appControlMeasureHealthData', [1, 0]),
    ('appControlMeasureHealthData', [0, 0]),
    ('realTimeDataUpload', [true, 0]),
    ('appControlSport', [1, 1]),
  ],
  'ecg': [
    ('startECGMeasurement', null),
    ('stopECGMeasurement', null),
    ('getECGResult', null),
  ],
  'device': [
    ('findDevice', [5, 1]),
    ('restoreFactorySettings', null),
  ],
  'unpair': [
    ('disconnectDevice', ''),
  ],
};

/// Stands in for PRANA's native side and keeps every call it receives.
class PranaNative {
  final List<NativeCall> calls = [];

  /// Answers by method; anything not listed answers "unavailable".
  final Map<String, Object?> answers = {
    'initPlugin': null,
    'scanDevice': [pranaScanResult],
    'connectDevice': true,
    'reconnectDevice': true,
    'disconnectDevice': true,
    'getBluetoothState': BluetoothState.connected,
    'stopScanDevice': null,
    'setReconnectEnabled': null,
    'clearQueue': null,
    'queryDeviceMCU': {'code': PluginState.succeed, 'data': 0},
    'queryDeviceBasicInfo': {'code': PluginState.succeed, 'data': {}},
    'queryDeviceMacAddress': {
      'code': PluginState.succeed,
      'data': 'AA:BB:CC:DD:EE:01',
    },
  };

  MockStreamHandlerEventSink? _events;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pranaChannel, (call) async {
      calls.add((call.method, call.arguments));
      if (answers.containsKey(call.method)) return answers[call.method];
      return {'code': PluginState.unavailable, 'data': ''};
    });
    messenger.setMockStreamHandler(
        pranaEventChannel,
        MockStreamHandler.inline(
            onListen: (_, events) => _events = events,
            onCancel: (_) => _events = null));
  }

  void remove() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pranaChannel, null);
    messenger.setMockStreamHandler(pranaEventChannel, null);
  }

  bool get isListenedTo => _events != null;

  void emit(Map<String, Object?> event) => _events!.success(event);

  /// The calls since the last [take].
  List<NativeCall> take() {
    final taken = List.of(calls);
    calls.clear();
    return taken;
  }
}

/// Compares calls by value, including maps and lists in the arguments.
void expectCalls(List<NativeCall> actual, List<NativeCall> expected) {
  expect([
    for (final call in actual) [call.$1, call.$2]
  ], [
    for (final call in expected) [call.$1, call.$2]
  ]);
}
