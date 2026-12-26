import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const svaraChannel = MethodChannel('vyana_svara/methods');
const svaraEventChannel = EventChannel('vyana_svara/events');

/// Stands in for SVARA's native side and keeps the calls it receives.
class SvaraNative {
  final List<MethodCall> calls = [];
  final Map<String, Object?> answers = {};
  final Map<String, PlatformException> errors = {};
  MockStreamHandlerEventSink? _events;

  List<String> get names => [for (final call in calls) call.method];

  void install() {
    answers
      ..clear()
      ..addAll({
        'state': 1,
        'scan': [
          {
            'id': 'AA:BB:CC:DD:EE:02',
            'name': 'JY Ring',
            'macAddress': 'AA:BB:CC:DD:EE:02',
            'rssi': -60,
          }
        ],
        'reconnect': true,
        'unpair': {'manualStep': false},
        'summary': {
          'batteryPercent': 71,
          'firmwareVersion': '1.5.2',
          'macAddress': 'aa:bb:cc:dd:ee:02',
          'features': {
            'heartRate': true,
            'bloodOxygen': true,
            'temperature': true,
            'stress': true,
            'hrv': true,
            'history': true,
            'steps': true,
            'holdToTalk': true,
            'ringRecordings': true,
            'factoryReset': true,
          },
        },
      });
    errors.clear();
    calls.clear();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(svaraChannel, (call) async {
      calls.add(call);
      final error = errors[call.method];
      if (error != null) throw error;
      final answer = answers[call.method];
      return answer is Function ? answer(call) : answer;
    });
    messenger.setMockStreamHandler(
        svaraEventChannel,
        MockStreamHandler.inline(
            onListen: (_, events) => _events = events,
            onCancel: (_) => _events = null));
  }

  void remove() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(svaraChannel, null);
    messenger.setMockStreamHandler(svaraEventChannel, null);
  }

  void emit(Map<String, Object?> event) => _events!.success(event);
}
