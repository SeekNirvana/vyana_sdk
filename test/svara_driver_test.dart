import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyana_sdk/src/svara_driver.dart';
import 'package:vyana_sdk/vyana_sdk.dart';

import 'support/svara_native.dart';

/// SVARA's data in the formats PRANA's data already has.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final native = SvaraNative();
  late SvaraDriver driver;
  late List<dynamic> events;

  final now = DateTime(2026, 7, 16, 12);
  int ringTime(int day, int hour, [int minute = 0]) =>
      DateTime.utc(2026, 7, day, hour, minute).millisecondsSinceEpoch ~/ 1000;

  setUp(() async {
    native.install();
    events = [];
    driver = SvaraDriver(now: () => now);
    await driver.start(events.add, isLogEnable: false);
    await pumpEventQueue();
    native.calls.clear();
  });
  tearDown(() async {
    await driver.shutDown();
    native.remove();
  });

  Future<void> emit(Map<String, Object?> event) async {
    native.emit(event);
    await pumpEventQueue();
  }

  test('the address is the ring\'s own, and never made up', () async {
    final mac = await driver.queryDeviceMacAddress();
    expect(mac!.statusCode, PluginState.succeed);
    expect(mac.data, 'AA:BB:CC:DD:EE:02');

    native.answers['summary'] = {'batteryPercent': 50};
    final none = await driver.queryDeviceMacAddress();
    expect(none!.statusCode, PluginState.unavailable);
  });

  test('monitoring sets only what the ring supports', () async {
    native.answers['summary'] = {
      'batteryPercent': 77,
      'firmwareVersion': '152',
      'features': {'heartRate': true, 'bloodOxygen': true, 'steps': true},
    };
    native.answers['setMonitoring'] = (MethodCall call) =>
        call.arguments['metric'] == 'temperature'
            ? throw PlatformException(code: 'UNSUPPORTED_OPERATION')
            : {'enabled': true, 'interval': 30};
    await driver.queryDeviceBasicInfo();
    expect(driver.capabilities.heartRate, isTrue);
    expect(driver.capabilities.bloodOxygen, isTrue);
    expect(driver.capabilities.stress, isFalse);
    expect(driver.capabilities.temperature, isFalse);
    expect(driver.capabilities.holdToTalk, isFalse);
    expect(driver.capabilities.steps, isTrue, reason: 'without a history');
    expect(driver.capabilities.sleep, isFalse);
    final feature = (await driver.getDeviceFeature())!;
    expect(feature.isSupportStep, isTrue);
    expect(feature.isSupportSleep, isFalse);

    final answer = await driver.setDeviceHealthMonitoringMode(
        isEnable: true, interval: 30);
    expect(answer!.statusCode, PluginState.succeed);
    expect({
      for (final call in native.calls)
        if (call.method == 'setMonitoring')
          call.arguments['metric']: call.arguments['enabled']
    }, {
      'heartRate': true,
      'bloodOxygen': true,
      'temperature': false,
    }, reason: 'the rest is switched off, and may be refused');
  });

  test('what the ring measures on its own schedule arrives too', () async {
    await emit({
      'type': 'reading',
      'kind': 'bloodOxygen',
      'value': 98,
      't': ringTime(16, 11, 40),
    });
    await emit(
        {'type': 'measurement', 'kind': 'bloodOxygen', 'state': 'completed'});
    expect(native.names, isNot(contains('startMeasurement')));
    expect(events, [
      {
        NativeEventType.deviceRealBloodOxygen: 98,
        kReadingTakenAtKey:
            DateTime(2026, 7, 16, 11, 40).millisecondsSinceEpoch,
      },
      {
        NativeEventType.deviceHealthDataMeasureStateChange: {
          'state': 1,
          'healthDataType':
              DeviceAppControlMeasureHealthDataType.bloodOxygen.index,
        },
      },
    ]);
  });

  group('history', () {
    setUp(() {
      native.answers['history'] = [
        {
          't': ringTime(16, 1),
          'steps': 0,
          'sleep': 3,
          'hr': 52,
          'spo2': 97,
          'temp': 36.4,
          'hrv': 30,
        },
        {'t': ringTime(16, 1, 5), 'steps': 0, 'sleep': 0, 'hr': 0},
        {'t': ringTime(16, 1, 10), 'steps': 0, 'sleep': 4, 'hr': 50},
        {
          't': ringTime(16, 9),
          'steps': 400,
          'calories': 15,
          'distance': 280,
          'hr': 80,
        },
      ];
    });

    test('one read serves every type of a sync, the next sync reads again',
        () async {
      for (var sync = 1; sync <= 2; sync++) {
        for (final type in [
          HealthDataType.step,
          HealthDataType.sleep,
          HealthDataType.heartRate,
          HealthDataType.combinedData,
        ]) {
          final answer = (await driver.queryDeviceHealthData(type))!;
          expect(answer.statusCode, PluginState.succeed);
          expect(answer.data, isNotEmpty);
        }
        expect(native.names, List.filled(sync, 'history'));
      }
    });

    test('uses the PRANA record types', () async {
      final steps = (await driver.queryDeviceHealthData(HealthDataType.step))!
          .data
          .cast<StepDataInfo>();
      expect(steps.fold<int>(0, (sum, record) => sum + record.step), 400);

      final night = (await driver.queryDeviceHealthData(HealthDataType.sleep))!
          .data
          .cast<SleepDataInfo>()
          .single;
      expect(night.isNewSleepProtocol, isTrue);
      expect([for (final part in night.list) part.sleepType],
          [SleepType.lightSleep, 0, SleepType.deepSleep]);

      final rates =
          (await driver.queryDeviceHealthData(HealthDataType.heartRate))!
              .data
              .cast<HeartRateDataInfo>();
      expect([for (final rate in rates) rate.heartRate], [52, 50, 80]);

      final vitals =
          (await driver.queryDeviceHealthData(HealthDataType.combinedData))!
              .data
              .cast<CombinedDataDataInfo>()
              .single;
      expect(vitals.hrv, 60, reason: 'doubled once');
      expect(vitals.bloodOxygen, 97);
      expect(vitals.temperature, 36.4);
      expect(vitals.startTimeStamp,
          DateTime(2026, 7, 16, 1).millisecondsSinceEpoch ~/ 1000);
    });

    test('a ring without records is a success without records', () async {
      native.answers['history'] = <Object?>[];
      for (final type in [
        HealthDataType.step,
        HealthDataType.sleep,
        HealthDataType.heartRate,
        HealthDataType.combinedData,
      ]) {
        final answer = (await driver.queryDeviceHealthData(type))!;
        expect(answer.statusCode, PluginState.succeed);
        expect(answer.data, isEmpty);
      }
    });

    test("the ring's own stress comes with the vitals, also alone", () async {
      native.answers['history'] = [
        {'t': ringTime(16, 1), 'spo2': 97, 'hrv': 24, 'stress': 5},
        {'t': ringTime(16, 1, 5), 'spo2': 96, 'stress': 0},
        {'t': ringTime(16, 1, 10), 'spo2': 0, 'hrv': 0, 'stress': 100},
        {'t': ringTime(16, 1, 15), 'spo2': 0, 'hrv': 0, 'stress': 255},
      ];
      final vitals =
          (await driver.queryDeviceHealthData(HealthDataType.combinedData))!
              .data
              .cast<CombinedDataDataInfo>();
      expect([for (final record in vitals) record.stress], [5, null, 100]);
      expect([for (final record in vitals) record.bloodOxygen], [97, 96, 0]);
    });

    test('a PRANA record has no stress, whatever the ring sends', () {
      final record = CombinedDataDataInfo.fromJson({
        'startTimeStamp': 1,
        'bloodOxygen': 97,
        'respirationRate': 15,
        'hrv': 40,
        'cvrr': 0,
        'stress': 50,
      });
      expect(record.stress, isNull);
    });

    test('sleep, vitals and activity kept apart give all kinds', () async {
      native.answers['history'] = [
        {'t': ringTime(16, 1), 'sleep': 3, 'hr': 52, 'spo2': 97, 'hrv': 24},
        {'t': ringTime(16, 1, 5), 'sleep': 4},
        {'t': ringTime(16, 9), 'steps': 30, 'calories': 1, 'distance': 23},
      ];
      Future<List> of(int type) async =>
          (await driver.queryDeviceHealthData(type))!.data;
      final SleepDataInfo night = (await of(HealthDataType.sleep)).single;
      expect(night.lightSleepSeconds, 300);
      expect(night.deepSleepSeconds, 300);
      expect(await of(HealthDataType.heartRate), hasLength(1));
      final CombinedDataDataInfo vitals =
          (await of(HealthDataType.combinedData)).single;
      expect(vitals.hrv, 48);
      expect(vitals.bloodOxygen, 97);
      final steps = await of(HealthDataType.step);
      expect(steps.fold<int>(0, (sum, record) => sum + record.step as int), 30);
    });

    test('a ring that does not answer for history has none to give', () async {
      native.errors['history'] =
          PlatformException(code: 'UNSUPPORTED_OPERATION');
      final answer = await driver.queryDeviceHealthData(HealthDataType.step);
      expect(answer!.statusCode, PluginState.unavailable);
    });

    test('a failed read is a failure, never an empty day', () async {
      native.errors['history'] = PlatformException(code: 'CONNECTION_LOST');
      final answer = await driver.queryDeviceHealthData(HealthDataType.step);
      expect(answer!.statusCode, PluginState.failed);
      native.errors.clear();
      final retry = await driver.queryDeviceHealthData(HealthDataType.sleep);
      expect(retry!.statusCode, PluginState.succeed);
    });
  });

  test('live readings look like PRANA events and carry their own time',
      () async {
    await emit({
      'type': 'reading',
      'kind': 'temperature',
      'value': 36.5,
      't': ringTime(16, 11, 58),
    });
    expect(events.single, {
      NativeEventType.deviceRealTemperature: '36.5',
      kReadingTakenAtKey: DateTime(2026, 7, 16, 11, 58).millisecondsSinceEpoch,
    });
  });

  test('measurement states use PRANA numbers', () async {
    for (final state in ['measuring', 'completed', 'stopped', 'failed']) {
      await emit(
          {'type': 'measurement', 'kind': 'bloodOxygen', 'state': state});
    }
    expect([
      for (final event in events)
        event[NativeEventType.deviceHealthDataMeasureStateChange]['state']
    ], [
      3,
      1,
      0,
      2
    ]);
  });

  test('live heart rate repeats, and makes room for another reading', () async {
    const live = DeviceRealTimeDataType.heartRate;
    final started = await driver.realTimeDataUpload(true, live);
    expect(started!.statusCode, PluginState.succeed);
    expect(native.names, ['startMeasurement']);

    await emit(
        {'type': 'measurement', 'kind': 'heartRate', 'state': 'completed'});
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(native.names, ['startMeasurement', 'startMeasurement']);

    native.calls.clear();
    await driver.appControlMeasureHealthData(
        true, DeviceAppControlMeasureHealthDataType.bloodOxygen);
    // The stop arrives after the new reading has begun and must not end it.
    await emit(
        {'type': 'measurement', 'kind': 'heartRate', 'state': 'stopped'});
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect([
      for (final call in native.calls) (call.method, call.arguments['kind'])
    ], [
      ('stopMeasurement', 'heartRate'),
      ('startMeasurement', 'bloodOxygen'),
    ]);

    await emit(
        {'type': 'measurement', 'kind': 'bloodOxygen', 'state': 'completed'});
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(native.calls.last.arguments['kind'], 'heartRate');

    await driver.realTimeDataUpload(false, live);
    native.calls.clear();
    await emit(
        {'type': 'measurement', 'kind': 'heartRate', 'state': 'stopped'});
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(native.calls, isEmpty);
  });

  test('live steps are the running total, unchanged', () async {
    native.answers['activity'] = {
      't': ringTime(16, 12),
      'steps': 5432,
      'calories': 200,
      'distance': 3900,
    };
    await driver.realTimeDataUpload(true, DeviceRealTimeDataType.step);
    expect(events.single[NativeEventType.deviceRealStep],
        {'step': 5432, 'distance': 3900, 'calories': 200});
  });

  test('monitoring is set per metric and must be confirmed', () async {
    Map<String, Object?> stored(MethodCall call) => {
          'enabled': call.arguments['enabled'],
          'interval': call.arguments['interval'],
        };
    native.answers['setMonitoring'] = stored;
    final answer =
        await driver.setDeviceHealthMonitoringMode(isEnable: true, interval: 1);
    expect(answer!.statusCode, PluginState.succeed);
    final calls =
        native.calls.where((call) => call.method == 'setMonitoring').toList();
    expect([for (final call in calls) call.arguments['metric']],
        ['heartRate', 'bloodOxygen', 'temperature']);
    expect(calls.first.arguments['interval'], 5);

    native.answers['setMonitoring'] =
        (MethodCall call) => {...stored(call), 'enabled': false};
    final refused = await driver.setDeviceHealthMonitoringMode(
        isEnable: true, interval: 30);
    expect(refused!.statusCode, PluginState.failed);
  });

  test('voice calls and events pass through', () async {
    final voice = RingVoice(driver.ring);
    final phases = <SvaraVoicePhase>[];
    voice.events.listen((event) => phases.add(event.phase));
    await voice.armHoldToTalk(SvaraVoiceDestination.voiceNote,
        directory: '/voice');
    expect(native.calls.single.arguments,
        {'destination': 'voiceNote', 'directory': '/voice', 'stream': false});
    await emit({'type': 'voice', 'phase': 'pressed'});
    await emit({'type': 'voice', 'phase': 'failed'});
    expect(phases, [SvaraVoicePhase.pressed, SvaraVoicePhase.failed]);

    native.answers['downloadOldest'] = {'path': '/a.wav', 'id': '1-2-3'};
    final file = await voice.downloadOldest(directory: '/voice');
    expect(native.calls.last.arguments['delete'], isFalse,
        reason: 'the ring keeps its copy unless the app asks');
    native.answers['deleteOldest'] = false;
    expect(await voice.deleteFromRing(file), isFalse);
    expect(native.calls.last.arguments, {'id': '1-2-3'});

    native.answers['stopRecording'] = true;
    expect(await voice.stopRecording(), isTrue);
    native.answers['stopRecording'] = null;
    expect(await voice.stopRecording(), isFalse);

    native.errors['recordings'] = PlatformException(code: 'NOT_CONNECTED');
    expect(
        voice.recordings(),
        throwsA(isA<SvaraException>()
            .having((e) => e.code, 'code', 'notConnected')));
  });
}
