import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyana_sdk/src/scan_budget.dart';
import 'package:vyana_sdk/src/svara_driver.dart';
import 'package:vyana_sdk/vyana_sdk.dart';

import 'support/prana_calls.dart';
import 'support/svara_native.dart';

const _savedPrana = SavedRing(
    kind: RingKind.prana,
    deviceIdentifier: '0A1B2C3D-0000-4000-8000-000000000001',
    macAddress: 'AA:BB:CC:DD:EE:01');
const _savedSvara =
    SavedRing(kind: RingKind.svara, deviceIdentifier: 'AA:BB:CC:DD:EE:02');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final prana = PranaNative();
  final svara = SvaraNative();
  late RingManager manager;

  setUp(() {
    prana.install();
    svara.install();
    manager = RingManager.forTest(svara: SvaraDriver());
  });
  tearDown(() async {
    prana.answers['getBluetoothState'] = BluetoothState.connected;
    prana.answers['connectDevice'] = true;
    VyanaSdk().cancelListening();
    prana.remove();
    svara.remove();
    prana.take();
  });

  group('with a PRANA ring paired', () {
    setUp(() async {
      await manager.initialize(savedRing: _savedPrana, isLogEnable: true);
    });
    // The SVARA ring SDK reconnects by itself, so it must never exist here.
    tearDown(() => expect(svara.names, isEmpty));

    test('the address comes from the PRANA ring', () async {
      prana.take();
      final mac = await manager.queryDeviceMacAddress();
      expect(mac!.data, 'AA:BB:CC:DD:EE:01');
      expectCalls(prana.take(), [('queryDeviceMacAddress', null)]);
    });

    test('every flow sends exactly what the plugin alone sends', () async {
      expectCalls(prana.take(), pranaFlows['start']!);

      final rings = await manager.scanDevice(time: 6);
      await manager.stopScanDevice();
      expect(rings.single.kind, RingKind.prana);
      expectCalls(prana.take(), pranaFlows['scan']!);

      expect(await manager.connectDevice(rings.single), isTrue);
      expect(await manager.getBluetoothState(), BluetoothState.connected);
      expectCalls(prana.take(), pranaFlows['connect']!);

      await manager.queryDeviceBasicInfo();
      await manager.getDeviceFeature();
      for (final type in [
        HealthDataType.step,
        HealthDataType.sleep,
        HealthDataType.heartRate,
        HealthDataType.bloodPressure,
        HealthDataType.combinedData,
        HealthDataType.invasiveComprehensiveData,
        HealthDataType.sportHistoryData,
      ]) {
        await manager.queryDeviceHealthData(type);
      }
      await manager.setDeviceHealthMonitoringMode(isEnable: true, interval: 30);
      await manager.deleteDeviceHealthData(HealthDataType.step);
      expectCalls(prana.take(), pranaFlows['sync']!);

      const heartRate = DeviceAppControlMeasureHealthDataType.heartRate;
      await manager.appControlMeasureHealthData(true, heartRate);
      await manager.appControlMeasureHealthData(false, heartRate);
      await manager.realTimeDataUpload(true);
      await manager.appControlSport(DeviceSportState.start, 1);
      expectCalls(prana.take(), pranaFlows['measure']!);

      await manager.startECGMeasurement();
      await manager.stopECGMeasurement();
      await manager.getECGResult();
      expectCalls(prana.take(), pranaFlows['ecg']!);

      await manager.findDevice();
      await manager.restoreFactorySettings();
      expectCalls(prana.take(), pranaFlows['device']!);

      expect(await manager.disconnectDevice(), isTrue);
      expectCalls(prana.take(), pranaFlows['unpair']!);
    });

    test('reconnect is one direct call, without a scan', () async {
      prana.take();
      expect(await manager.reconnect(_savedPrana), isTrue);
      expectCalls(prana.take(),
          [('reconnectDevice', '0A1B2C3D-0000-4000-8000-000000000001')]);
    });

    test('a failed reconnect keeps the ring paired', () async {
      prana.answers['reconnectDevice'] = false;
      expect(await manager.reconnect(_savedPrana), isFalse);
      prana.answers['reconnectDevice'] = true;
      expect(manager.pairedKind, RingKind.prana);
      expect((await manager.scanDevice()).single.kind, RingKind.prana);
    });

    test('events arrive unchanged, and readings get their arrival time',
        () async {
      final events = <dynamic>[];
      final readings = <RingReading>[];
      manager.onListening(events.add);
      manager.readings.listen(readings.add);
      await pumpEventQueue();
      prana.emit({NativeEventType.deviceRealHeartRate: 64});
      await pumpEventQueue();
      expect(events, [
        {NativeEventType.deviceRealHeartRate: 64}
      ]);
      expect(readings.single.value, 64);
      expect(readings.single.ring, RingKind.prana);
      expect(DateTime.now().difference(readings.single.takenAt).inSeconds, 0);
    });

    test('has PRANA capabilities and no voice', () {
      expect(manager.capabilities.ecg, isTrue);
      expect(manager.capabilities.renameOnRing, isTrue);
      expect(manager.voice, isNull);
    });
  });

  group('with a SVARA ring paired', () {
    setUp(() async {
      await manager.initialize(savedRing: _savedSvara);
      expect(await manager.reconnect(_savedSvara), isTrue);
    });
    // Its auto-reconnect must not interfere, so PRANA is not even started.
    tearDown(() => expect(prana.calls, isEmpty));

    test('scans, state and data use the SVARA ring only', () async {
      svara.answers['state'] = 2;
      expect((await manager.scanDevice()).single.kind, RingKind.svara);
      expect(await manager.getBluetoothState(), BluetoothState.connected);
      final info = (await manager.queryDeviceBasicInfo())!;
      expect(info.data.batteryPower, 71);
      expect(info.data.firmwareVersion, '1.5.2');
      expect(info.data.deviceType, DeviceType.ring);
    });

    test('what the ring cannot do is "unavailable"', () async {
      final answers = [
        await manager.findDevice(),
        await manager.startECGMeasurement(),
        await manager.stopECGMeasurement(),
        await manager.appControlSport(DeviceSportState.start, 1),
        await manager.deleteDeviceHealthData(HealthDataType.step),
        await manager.queryDeviceHealthData(HealthDataType.bloodPressure),
        await manager.appControlMeasureHealthData(
            true, DeviceAppControlMeasureHealthDataType.hrv),
        await manager.appControlMeasureHealthData(
            true, DeviceAppControlMeasureHealthDataType.bloodPressure),
      ];
      expect(answers.map((answer) => answer!.statusCode),
          everyElement(PluginState.unavailable));
      expect(await manager.getECGResult(), isNull);
      expect(svara.names, isNot(contains('startMeasurement')));
    });

    test('capabilities follow what this ring reports', () async {
      expect(manager.capabilities.holdToTalk, isTrue);
      expect(manager.voice, isNotNull);
      final features = (await manager.getDeviceFeature())!;
      expect(features.isSupportHeartRate, isTrue);
      expect(features.isSupportFindDevice, isFalse);
      expect(features.isSupportBloodPressure, isFalse);
    });

    test('an SDK that cannot start is a failed reconnect, not an error',
        () async {
      final other = RingManager.forTest(svara: SvaraDriver());
      svara.errors['start'] = PlatformException(code: 'PERMISSION_DENIED');
      await other.initialize(savedRing: _savedSvara);
      expect(await other.reconnect(_savedSvara), isFalse);
      expect(other.pairedKind, RingKind.svara);
      svara.errors.clear();
      expect(await other.reconnect(_savedSvara), isTrue);
    });

    test('unpair stops the SVARA SDK and passes on the manual step', () async {
      svara.answers['unpair'] = {'manualStep': true};
      final result = await manager.unpair();
      expect(result.unpaired, isTrue);
      expect(result.manualStepNeeded, isTrue);
      expect(manager.pairedKind, isNull);
      expect(svara.names, containsAllInOrder(['unpair', 'stop']));
      expect(prana.take().map((call) => call.$1), ['initPlugin']);
    });

    test('a ring that does not answer stays paired', () async {
      svara.errors['unpair'] = PlatformException(code: 'BUSY');
      expect((await manager.unpair()).unpaired, isFalse);
      expect(manager.pairedKind, RingKind.svara);
    });
  });

  group('with no ring paired', () {
    test('starts PRANA only, and SVARA with the first scan', () async {
      await manager.initialize();
      expect(prana.take().map((call) => call.$1), ['initPlugin']);
      expect(svara.names, isEmpty);
      expect(manager.capabilities, same(RingCapabilities.none));

      final rings = await manager.scanDevice(time: 6);
      expect(rings.map((ring) => ring.kind),
          unorderedEquals([RingKind.prana, RingKind.svara]));
      expect(svara.names, ['start', 'scan']);
    });

    test('one ring found by both is listed once, as SVARA', () async {
      prana.answers['scanDevice'] = [
        pranaScanResult,
        {...pranaScanResult, 'macAddress': 'aa:bb:cc:dd:ee:02'},
      ];
      await manager.initialize();
      final rings = await manager.scanDevice();
      prana.answers['scanDevice'] = [pranaScanResult];
      expect([
        for (final ring in rings) (ring.macAddress, ring.kind)
      ], [
        ('AA:BB:CC:DD:EE:02', RingKind.svara),
        ('AA:BB:CC:DD:EE:01', RingKind.prana),
      ]);
    });

    test('a SVARA failure does not hide PRANA rings', () async {
      svara.errors['start'] = PlatformException(code: 'DISPOSED');
      await manager.initialize();
      expect((await manager.scanDevice()).single.kind, RingKind.prana);
    });

    test('picking SVARA shuts PRANA down before connecting', () async {
      await manager.initialize();
      final rings = await manager.scanDevice();
      prana.take();
      svara.calls.clear();
      var pranaCallsAtConnect = -1;
      svara.answers['connect'] = (MethodCall _) {
        pranaCallsAtConnect = prana.calls.length;
        return null;
      };
      final ring = rings.firstWhere((ring) => ring.kind == RingKind.svara);
      expect(await manager.connectDevice(ring), isTrue);
      expect(manager.pairedKind, RingKind.svara);
      final calls = prana.take();
      expectCalls(calls, [
        ('setReconnectEnabled', false),
        ('stopScanDevice', null),
        ('getBluetoothState', null),
        ('disconnectDevice', ''),
      ]);
      expect(pranaCallsAtConnect, calls.length);
      expect(prana.isListenedTo, isFalse);
    });

    test('picking PRANA removes the SVARA SDK before connecting', () async {
      await manager.initialize();
      final rings = await manager.scanDevice();
      prana.take();
      svara.calls.clear();
      final ring = rings.firstWhere((ring) => ring.kind == RingKind.prana);
      expect(await manager.connectDevice(ring), isTrue);
      expect(svara.names, ['stop']);
      expectCalls(prana.take(), [('connectDevice', 'AA:BB:CC:DD:EE:01')]);
    });

    test('a failed first connect leaves no ring paired and PRANA running',
        () async {
      await manager.initialize();
      final rings = await manager.scanDevice();
      svara.errors['connect'] = PlatformException(code: 'CONNECTION_LOST');
      final ring = rings.firstWhere((ring) => ring.kind == RingKind.svara);
      prana.take();
      expect(await manager.connectDevice(ring), isFalse);
      expect(manager.pairedKind, isNull);
      expect(svara.names.last, 'stop');
      expect(prana.take().last, ('setReconnectEnabled', true));
      expect(prana.isListenedTo, isTrue);
    });

    test('the app can use the ring as soon as "connected" arrives', () async {
      await manager.initialize();
      final rings = await manager.scanDevice();
      prana.take();
      RingCapabilities? seen;
      manager.onListening((event) {
        if (event[NativeEventType.bluetoothStateChange] ==
            BluetoothState.connected) {
          seen = manager.capabilities;
        }
      });
      svara.answers['connect'] = (MethodCall _) async {
        svara.emit({
          'type': 'connection',
          'state': 2,
          'device': {'id': 'AA:BB:CC:DD:EE:02', 'name': 'JY Ring'},
        });
        await pumpEventQueue();
        return null;
      };
      await manager.connectDevice(
          rings.firstWhere((ring) => ring.kind == RingKind.svara));
      expect(seen?.holdToTalk, isTrue);
    });
  });

  test('switched off, SVARA is never touched', () async {
    final off = RingManager.forTest();
    await off.initialize(savedRing: _savedSvara);
    expect(off.pairedKind, isNull);
    expect(off.availableKinds, [RingKind.prana]);
    expect((await off.scanDevice()).single.kind, RingKind.prana);
    expect(await off.reconnect(_savedSvara), isFalse);
    expect(svara.names, isEmpty);
  });

  group('saved rings', () {
    test('without a kind are PRANA', () {
      final ring = SavedRing.fromJson({
        'name': 'My ring',
        'address': 'AA:BB:CC:DD:EE:01',
        'deviceId': 0,
        'rssiValue': -50,
      });
      expect(ring.kind, RingKind.prana);
      expect(ring.deviceIdentifier, 'AA:BB:CC:DD:EE:01');
      expect(RingKind.fromSaved('something newer'), RingKind.prana);
    });

    test('keep their kind', () {
      final saved = SavedRing.fromJson(_savedSvara.toJson());
      expect(saved.kind, RingKind.svara);
      expect(saved.deviceIdentifier, _savedSvara.deviceIdentifier);
    });

    test('are read with the kind under the plain key too', () {
      final json = {'kind': 'svara', 'address': 'AA:BB:CC:DD:EE:02'};
      expect(SavedRing.fromJson(json).kind, RingKind.svara);
    });
  });

  test('the scan budget never exceeds five starts in 30 seconds', () {
    var now = DateTime(2026);
    final budget = ScanBudget(now: () => now);
    expect(budget.delayFor(3), Duration.zero);
    budget.record(3);
    now = now.add(const Duration(seconds: 10));
    expect(budget.delayFor(2), Duration.zero);
    expect(budget.delayFor(3), const Duration(seconds: 21));
    now = now.add(const Duration(seconds: 21));
    expect(budget.delayFor(3), Duration.zero);
  });
}
