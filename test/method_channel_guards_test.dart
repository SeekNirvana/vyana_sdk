import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyana_sdk/yc_product_plugin.dart';
import 'package:vyana_sdk/yc_product_plugin_method_channel.dart';
import 'package:vyana_sdk/yc_product_plugin_platform_interface.dart';

/// These tests cover the Dart-side hardening added during the vyana_sdk
/// recreation (v0.2.5–v0.2.7): the async-diagnosis guard in [getECGResult] and
/// the type-safe parsing in [queryDeviceBasicInfo]. They mock the native
/// method channel so the guards can be exercised without a real ring.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel =
      MethodChannel('ycaviation.com/yc_product_plugin_method_channel');

  final platform = MethodChannelYcProductPlugin();

  /// Installs a mock native handler that returns [response] for [expectMethod].
  void mockNative(String expectMethod, Object? response) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      expect(call.method, expectMethod);
      return response;
    });
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('the default platform instance is the method-channel implementation',
      () {
    expect(YcProductPluginPlatform.instance,
        isInstanceOf<MethodChannelYcProductPlugin>());
  });

  group('getECGResult (v0.2.5/0.2.6 async-diagnosis guard)', () {
    test('returns null when the AI diagnosis is not ready (data is empty string)',
        () async {
      // Native returns an empty string for `data` until the on-device AI
      // diagnosis completes; the guard must return null so callers retry
      // instead of hitting a "String is not a subtype of Map" cast crash.
      mockNative('getECGResult', {'code': PluginState.succeed, 'data': ''});

      final result = await platform.getECGResult();

      expect(result, isNull);
    });

    test('parses a valid diagnosis map into a PluginResponse', () async {
      mockNative('getECGResult', {
        'code': PluginState.succeed,
        'data': {'hearRate': 72, 'qrsType': 1, 'afflag': false},
      });

      final result = await platform.getECGResult();

      expect(result, isNotNull);
      expect(result!.statusCode, PluginState.succeed);
      expect(result.data.hearRate, 72);
      expect(result.data.qrsType, 1);
      expect(result.data.afFlag, isFalse);
    });
  });

  group('queryDeviceBasicInfo (v0.2.7 type-safe parsing)', () {
    test('parses a well-formed basic-info map', () async {
      mockNative('queryDeviceBasicInfo', {
        'code': PluginState.succeed,
        'data': {
          'deviceID': 1234,
          'deviceType': 0,
          'batteryStatus': 0,
          'batteryPower': 88,
          'firmwareMajorVersion': 3,
          'firmwareSubVersion': 7,
        },
      });

      final response = await platform.queryDeviceBasicInfo();

      expect(response, isNotNull);
      expect(response!.statusCode, PluginState.succeed);
      expect(response.data.deviceID, 1234);
      expect(response.data.batteryPower, 88);
      // firmwareVersion pads the sub-version to two digits.
      expect(response.data.firmwareVersion, '3.07');
    });
  });
}
