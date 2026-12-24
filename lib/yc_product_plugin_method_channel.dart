import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vyana_sdk/yc_product_plugin.dart';

import 'yc_product_plugin_platform_interface.dart';
import 'yc_product_plugin_data_type.dart';

class MethodChannelYcProductPlugin extends YcProductPluginPlatform {
  @visibleForTesting

  /// method channel
  final methodChannel =
      const MethodChannel('ycaviation.com/yc_product_plugin_method_channel');

  /// event channel
  final eventChannel =
      const EventChannel('ycaviation.com/yc_product_plugin_event_channel');

  /// Listeners
  void Function(dynamic event)? onData;

  /// Subscription - avoids subscribing to the eventChannel more than once
  StreamSubscription? _subscription;

  // MARK: - Subscription

  /// Upgrade progress
  OTAProcessCallback? _otaCallback;

  /// Initialize the channels
  void initChannel() {
    methodChannel.setMethodCallHandler((call) async {
      // debugPrint("Native call ${call.toString}");

      String method = call.method;
      dynamic arguments = call.arguments;

      switch (method) {
        case "upgradeState":
          debugPrint("ota arguments ${arguments.toString()}");
          final info = arguments as Map;
          int code = info["code"];
          double process = double.parse(info["progress"].toString());
          String? error = info["error"];
          // if (_otaCallback != null) {
          // _otaCallback!(code, process, error);
          _otaCallback?.call(code, process, error);
        // }

        default:
          break;
      }
    });

    // eventChannel.receiveBroadcastStream().listen((event) {
    //
    // });

    // _subscription = eventChannel.receiveBroadcastStream().listen((event) {
    //
    //   if (onData != null) {
    //     onData!(event);
    //   }
    //
    //   // final eventMap = event;
    //   //
    //   // // Find the phone
    //   // if (eventMap.keys.contains(NativeEventType.deviceControlFindPhoneStateChange)) {
    //   //   final int index = eventMap[NativeEventType.deviceControlFindPhoneStateChange];
    //   //   final state = DeviceControlState.values[index];
    //   //
    //   //   onData({
    //   //     NativeEventType.deviceControlFindPhoneStateChange: state,
    //   //   });
    //   //
    //   //   return;
    //   // }
    //   //
    //   // // Photo
    //   // if (eventMap.keys.contains(NativeEventType.deviceControlPhotoStateChange)) {
    //   //   final int index = eventMap[NativeEventType.deviceControlPhotoStateChange];
    //   //   final state = DeviceControlPhotoState.values[index];
    //   //
    //   //   onData({
    //   //     NativeEventType.deviceControlFindPhoneStateChange: state,
    //   //   });
    //   //
    //   //   return;
    //   // }
    //
    // }, onError: (error) {
    //   debugPrint("Error ${error.toString()}");
    // });
  }

  /// Get the device's platform
  @override
  Future<String?> getPlatformVersion() async {
    final version =
        await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  // MARK: - Bluetooth devices
  @override
  Future<void> initPlugin(
      {bool isReconnectEnable = true, bool isLogEnable = false}) async {
    // Initialize
    initChannel();

    await methodChannel
        .invokeMethod("initPlugin", [isReconnectEnable, isLogEnable]);
  }

  @override
  Future<void> setReconnectEnabled(bool isReconnectEnable) async {
    await methodChannel.invokeMethod("setReconnectEnabled", isReconnectEnable);
  }

  @override
  void cancelListening() {
    // debugPrint("===== Subscription cancelled ==== ");
    _subscription?.cancel();
    _subscription = null;
  }

  /// Start listening
  @override
  void onListening(void Function(dynamic event) onData) {
    _subscription?.cancel();

    _subscription = eventChannel.receiveBroadcastStream().listen((event) async {
      if (event is! Map) {
        return;
      }

      debugPrint("===== onListening ==== " +
          event.keys.toString() +
          "====" +
          event.values.toString());

      // Handle reconnecting
      if (event.keys.contains(NativeEventType.bluetoothStateChange) &&
          event.keys.contains(NativeEventType.deviceInfo)) {
        final int connectState = event[NativeEventType.bluetoothStateChange];
        debugPrint("===== onListening connectState ==== $connectState");
        if (connectState == BluetoothState.connected) {
          final deviceInfo = event[NativeEventType.deviceInfo];

          final connectedDevice = BluetoothDevice.formJson(deviceInfo);

          debugPrint("===== onListening deviceInfo ==== $deviceInfo");

          // Clear the queue
          clearQueue();

          debugPrint("===== onListening getDeviceFeature");
          getDeviceFeature(device: connectedDevice);
          debugPrint("===== onListening queryDeviceMCU");
          queryDeviceMCU(device: connectedDevice);
          debugPrint("===== onListening queryDeviceModel");
          queryDeviceModel(device: connectedDevice);
          debugPrint("===== onListening end");
          // connectedDevice.deviceFeature = feature;
          // connectedDevice.mcuPlatform = mcu?.data;
          // connectedDevice.deviceModel = deviceModel?.data;

          YcProductPlugin().connectedDevice = connectedDevice;
        }
      }

      // Run the callback
      onData(event);
    });
  }

  @override
  Future<void> clearQueue() async {
    await methodChannel.invokeMethod("clearQueue");
  }

  @override
  Future<List<BluetoothDevice>?> scanDevice({int time = 6}) async {
    final devices = await methodChannel.invokeListMethod("scanDevice", time);

    if (devices?.isEmpty ?? false) {
      return [];
    }
    print("Device list $devices");
    return List<BluetoothDevice>.generate(devices?.length ?? 0, (index) {
      return BluetoothDevice.formJson(devices?[index]);
    });
  }

  @override
  Future<void> stopScanDevice() async {
    await methodChannel.invokeMethod("stopScanDevice");
  }

  @override
  Future<void> exitScanDevice() async {
    if (Platform.isAndroid) {
      await methodChannel.invokeMethod("exitScanDevice");
    }
  }

  @override
  Future<void> resetBond() async {
    if (Platform.isAndroid) {
      await methodChannel.invokeMethod("resetBond");
    }
  }

  @override
  Future<bool?> connectDevice(String deviceIdentifier) async {
    return await methodChannel.invokeMethod<bool>(
        "connectDevice", deviceIdentifier);
  }

  static final RegExp _macPattern =
      RegExp(r'^[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}$');

  /// The address the platform reconnects by, or null when nothing usable was
  /// saved: a MAC address on Android, the CoreBluetooth identifier on iOS.
  @visibleForTesting
  static String? reconnectAddress(
      {String? deviceIdentifier, String? macAddress, required bool isAndroid}) {
    final saved = [macAddress, deviceIdentifier]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty);
    for (final value in saved) {
      if (_macPattern.hasMatch(value) == isAndroid) return value;
    }
    return null;
  }

  @override
  Future<bool> reconnectDevice(
      {String? deviceIdentifier, String? macAddress}) async {
    final address = reconnectAddress(
        deviceIdentifier: deviceIdentifier,
        macAddress: macAddress,
        isAndroid: Platform.isAndroid);
    if (address == null) return false;
    try {
      return await methodChannel.invokeMethod<bool>(
              "reconnectDevice", address) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool?> disconnectDevice({String deviceIdentifier = ""}) async {
    return await methodChannel.invokeMethod<bool>(
        "disconnectDevice", deviceIdentifier);
  }

  @override
  Future<int?> getBluetoothState() async {
    return await methodChannel.invokeMethod<int>("getBluetoothState");
  }

  /// Get the feature list
  @override
  Future<DeviceFeature?> getDeviceFeature({BluetoothDevice? device}) async {
    try {
      final result = await methodChannel.invokeMethod("getDeviceFeature");
      final code = result?["code"];

      if (code == PluginState.succeed) {
        final map = result?["data"];
        if (device != null)
          device.deviceFeature = DeviceFeature.fromJson(map as Map);
        return DeviceFeature.fromJson(map as Map);
      }

      // code == unavailable means connected but the capability bitmap has not
      // populated yet (common on iOS after auto-reconnect); the caller can retry.
      debugPrint('getDeviceFeature returned code=$code (no capabilities yet)');
    } catch (e) {
      print('Getting the device features failed: $e');
      // Return the default DeviceFeature or null
      return null;
    }
    return null;
  }

  @override
  Future<PluginResponse<List>?> queryDeviceHealthData(
      int healthDataType) async {
    final result = await methodChannel.invokeMethod(
        "queryDeviceHealthData", healthDataType);

    final code = result?["code"];

    int statusCode = code;
    List list = [];

    // Parse only if there is data
    if (code == PluginState.succeed) {
      final data = result?["data"] as List;

      switch (healthDataType) {
        case HealthDataType.step:
          for (var element in data) {
            StepDataInfo info = StepDataInfo.fromJson(element as Map);
            list.add(info);
          }

        case HealthDataType.sleep:
          debugPrint("Sleep");
          for (var element in data) {
            SleepDataInfo info = SleepDataInfo.fromJson(element as Map);
            list.add(info);
          }

        // Heart rate
        case HealthDataType.heartRate:
          for (var element in data) {
            HeartRateDataInfo info = HeartRateDataInfo.fromJson(element as Map);
            list.add(info);
          }

        case HealthDataType.bloodPressure:
          for (var element in data) {
            BloodPressureDataInfo info =
                BloodPressureDataInfo.fromJson(element as Map);
            list.add(info);
          }

        case HealthDataType.combinedData:
          for (var element in data) {
            CombinedDataDataInfo info =
                CombinedDataDataInfo.fromJson(element as Map);
            list.add(info);
          }

        case HealthDataType.invasiveComprehensiveData:
          for (var element in data) {
            InvasiveComprehensiveDataInfo info =
                InvasiveComprehensiveDataInfo.fromJson(element as Map);
            list.add(info);
          }

        case HealthDataType.sportHistoryData:
          for (var element in data) {
            SportModeDataInfo info = SportModeDataInfo.fromJson(element as Map);
            list.add(info);
          }

        case HealthDataType.bodyIndexData:
          for (var element in data) {
            BodyIndexDataInfo info = BodyIndexDataInfo.fromJson(element);
            list.add(info);
          }
        case HealthDataType.historyWearData:
          for (var element in data) {
            HistoryWearInfo info = HistoryWearInfo.fromJson(element);
            list.add(info);
          }
      }
    }

    return PluginResponse(statusCode, list);
  }

  @override
  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType) async {
    final result = await methodChannel.invokeMethod(
        "deleteDeviceHealthData", healthDataType);

    int statusCode = result?["code"];
    final data = result?["data"];

    return PluginResponse(statusCode, data);
  }

  @override
  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo() async {
    try {
      final result = await methodChannel
          .invokeMethod<Map>('queryDeviceBasicInfo')
          .timeout(const Duration(seconds: 8));

      final int statusCode = result?["code"];
      final dict = result?["data"];
      final info = DeviceBasicInfo.fromJson(dict);

      return PluginResponse(statusCode, info);
    } on TimeoutException {
      return PluginResponse(PluginState.failed, DeviceBasicInfo.fromJson({}));
    }
  }

  @override
  Future<PluginResponse<String>?> queryDeviceMacAddress() async {
    final info = await methodChannel.invokeMethod<Map>('queryDeviceMacAddress');

    final int statusCode = info?["code"];
    final macAddress = info?["data"] ?? "";

    return PluginResponse(statusCode, macAddress);
  }

  @override
  Future<PluginResponse<String>?> queryDeviceModel(
      {BluetoothDevice? device}) async {
    final info = await methodChannel.invokeMethod<Map>('queryDeviceModel');

    final int statusCode = info?["code"];
    final model = info?["data"] ?? "";
    if (device != null) device.deviceModel = model;
    return PluginResponse(statusCode, model);
  }

  @override
  Future<PluginResponse<DeviceMcuPlatform>?> queryDeviceMCU(
      {BluetoothDevice? device}) async {
    final info = await methodChannel.invokeMethod<Map>('queryDeviceMCU');

    final int statusCode = info?["code"];
    int mcu = info?["data"] ?? 0;
    if (mcu > 4) {
      mcu = 0;
    }
    DeviceMcuPlatform mcuPlatform = DeviceMcuPlatform.values[mcu];
    if (device != null) device.mcuPlatform = mcuPlatform;
    return PluginResponse(statusCode, mcuPlatform);
  }

  /// Set the time
  @override
  Future<PluginResponse?> setDeviceSyncPhoneTime() async {
    final info =
        await methodChannel.invokeMethod<Map>('setDeviceSyncPhoneTime');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the step goal
  @override
  Future<PluginResponse?> setDeviceStepGoal(int step) async {
    final info =
        await methodChannel.invokeMethod<Map>('setDeviceStepGoal', step);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the sleep goal
  @override
  Future<PluginResponse?> setDeviceSleepGoal(int hour, int minute) async {
    final info = await methodChannel
        .invokeMethod<Map>('setDeviceSleepGoal', [hour, minute]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the user information
  @override
  Future<PluginResponse?> setDeviceUserInfo(
      int height, int weight, int age, DeviceUserGender gender) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceUserInfo', [height, weight, gender.index, age]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Skin color setting
  @override
  Future<PluginResponse?> setDeviceSkinColor(
      {DeviceSkinColorLevel level = DeviceSkinColorLevel.yellow}) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceSkinColor', level.index);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the units
  @override
  Future<PluginResponse?> setDeviceUnit(
      {DeviceDistanceUnit distance = DeviceDistanceUnit.km,
      DeviceWeightUnit weight = DeviceWeightUnit.kg,
      DeviceTemperatureUnit temperature = DeviceTemperatureUnit.celsius,
      DeviceTimeFormat timeFormat = DeviceTimeFormat.h24,
      DeviceBloodGlucoseOrBloodFatUnit bloodGlucoseOrBloodFat =
          DeviceBloodGlucoseOrBloodFatUnit.millimolePerLiter,
      DeviceUricAcidUnit uricAcid =
          DeviceUricAcidUnit.microMolePerLiter}) async {
    final info = await methodChannel.invokeMethod<Map>('setDeviceUnit', [
      distance.index,
      weight.index,
      temperature.index,
      timeFormat.index,
      bloodGlucoseOrBloodFat.index,
      uricAcid.index
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Anti-loss setting
  @override
  Future<PluginResponse?> setDeviceAntiLost(bool isEnable) async {
    final info =
        await methodChannel.invokeMethod<Map>('setDeviceAntiLost', isEnable);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set do not disturb
  @override
  Future<PluginResponse?> setDeviceNotDisturb(bool isEnable, int startHour,
      int startMinute, int endHour, int endMinute) async {
    final info = await methodChannel.invokeMethod<Map>('setDeviceNotDisturb',
        [isEnable ? 1 : 0, startHour, startMinute, endHour, endMinute]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the language
  /// language - DeviceLanguageType
  @override
  Future<PluginResponse?> setDeviceLanguage(int language) async {
    final info =
        await methodChannel.invokeMethod<Map>('setDeviceLanguage', language);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Sedentary reminder
  @override
  Future<PluginResponse?> setDeviceSedentary(
      bool isEnable,
      int startHour1,
      int startMinute1,
      int endHour1,
      int endMinute1,
      int startHour2,
      int startMinute2,
      int endHour2,
      int endMinute2,
      int interval,
      Set<int> repeat) async {
    int repeatValue = 0;
    for (var element in repeat) {
      repeatValue += element;
    }

    if (isEnable) {
      repeatValue += 0x80;
    }

    final info = await methodChannel.invokeMethod<Map>('setDeviceSedentary', [
      startHour1,
      startMinute1,
      endHour1,
      endMinute1,
      startHour2,
      startMinute2,
      endHour2,
      endMinute2,
      interval,
      repeatValue
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  @override
  Future<PluginResponse?> setDeviceWearingPosition(
      DeviceWearingPositionType wearingPosition) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceWearingPosition', wearingPosition.index);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the phone's system information
  @override
  Future<PluginResponse?> setPhoneSystemInfo() async {
    final info = await methodChannel.invokeMethod<Map>('setPhoneSystemInfo');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Raise the wrist to wake the screen
  @override
  Future<PluginResponse?> setDeviceWristBrightScreen(bool isEnable) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceWristBrightScreen', isEnable);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Brightness setting
  @override
  Future<PluginResponse?> setDeviceDisplayBrightness(
      DeviceDisplayBrightnessLevel level) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceDisplayBrightness', level.index);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Health monitoring (heart rate monitoring)
  @override
  Future<PluginResponse?> setDeviceHealthMonitoringMode(
      {bool isEnable = true, int interval = 60}) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceHealthMonitoringMode', [isEnable ? 1 : 0, interval]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Temperature monitoring (normally not needed)
  @override
  Future<PluginResponse?> setDeviceTemperatureMonitoringMode(
      {bool isEnable = true, int interval = 60}) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceTemperatureMonitoringMode', [isEnable ? 1 : 0, interval]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Heart rate alarm
  @override
  Future<PluginResponse?> setDeviceHeartRateAlarm(
      {bool isEnable = true,
      int maxHeartRate = 100,
      int minHeartRate = 30}) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceHeartRateAlarm',
        [isEnable ? 1 : 0, maxHeartRate, minHeartRate]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Blood pressure alarm
  @override
  Future<PluginResponse?> setDeviceBloodPressureAlarm(
      bool isEnable,
      int maximumSystolicBloodPressure,
      int maximumDiastolicBloodPressure,
      int minimumSystolicBloodPressure,
      int minimumDiastolicBloodPressure) async {
    final info =
        await methodChannel.invokeMethod<Map>('setDeviceBloodPressureAlarm', [
      isEnable ? 1 : 0,
      maximumSystolicBloodPressure,
      maximumDiastolicBloodPressure,
      minimumSystolicBloodPressure,
      minimumDiastolicBloodPressure
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Blood oxygen alarm
  @override
  Future<PluginResponse?> setDeviceBloodOxygenAlarm(
      {bool isEnable = true, int minimum = 90}) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceBloodOxygenAlarm', [isEnable ? 1 : 0, minimum]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Respiratory rate alarm
  @override
  Future<PluginResponse?> setDeviceRespirationRateAlarm(
      bool isEnable, int maximum, int minimum) async {
    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceRespirationRateAlarm', [isEnable ? 1 : 0, maximum, minimum]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Temperature alarm
  @override
  Future<PluginResponse?> setDeviceTemperatureAlarm(bool isEnable,
      String maximumTemperature, String minimumTemperature) async {
    int highTemperatureIntegerValue = 0;
    int highTemperatureDecimalValue = 0;
    int lowTemperatureIntegerValue = 0;
    int lowTemperatureDecimalValue = 0;

    // Upper limit
    if (maximumTemperature.contains(".")) {
      final tem = maximumTemperature.split(".");
      highTemperatureIntegerValue = num.parse(tem.first).toInt();
      highTemperatureDecimalValue = num.parse(tem.last).toInt();
    } else {
      highTemperatureIntegerValue = num.parse(maximumTemperature).toInt();
      highTemperatureDecimalValue = 0;
    }

    // Lower limit
    if (minimumTemperature.contains(".")) {
      final tem = minimumTemperature.split(".");
      lowTemperatureIntegerValue = num.parse(tem.first).toInt();
      lowTemperatureDecimalValue = num.parse(tem.last).toInt();
    } else {
      lowTemperatureIntegerValue = num.parse(minimumTemperature).toInt();
      lowTemperatureDecimalValue = 0;
    }

    final info =
        await methodChannel.invokeMethod<Map>('setDeviceTemperatureAlarm', [
      isEnable ? 1 : 0,
      highTemperatureIntegerValue,
      highTemperatureDecimalValue,
      lowTemperatureIntegerValue,
      lowTemperatureDecimalValue
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Get the theme
  @override
  Future<PluginResponse<DeviceThemeInfo>?> queryDeviceTheme() async {
    final info = await methodChannel.invokeMethod<Map>('queryDeviceTheme');

    final int statusCode = info?["code"];
    final Map dict = info?["data"];

    final theme = DeviceThemeInfo.fromJson(dict);

    return PluginResponse(statusCode, theme);
  }

  /// Set the theme
  @override
  Future<PluginResponse?> setDeviceTheme(int index) async {
    final info = await methodChannel.invokeMethod<Map>('setDeviceTheme', index);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Set the time of the sleep reminder
  @override
  Future<PluginResponse?> setDeviceSleepReminder(
      bool isEnable, int hour, int minute, Set<int> repeat) async {
    int repeatValue = 0;
    for (var element in repeat) {
      repeatValue += element;
    }

    if (isEnable) {
      repeatValue += 0x80;
    }

    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceSleepReminder', [hour, minute, repeatValue]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Notification switch (ANCS)
  /// items - DeviceInfoPushType members
  @override
  Future<PluginResponse?> setDeviceInfoPush(
      bool isEnable, Set<DeviceInfoPushType> items) async {
    int item1 = 0;
    int item2 = 0;
    int item3 = 0;

    for (var element in items) {
      switch (element) {
        case DeviceInfoPushType.call:
          item1 += (1 << 7);

        case DeviceInfoPushType.sms:
          item1 += (1 << 6);

        case DeviceInfoPushType.email:
          item1 += (1 << 5);

        case DeviceInfoPushType.wechat:
          item1 += (1 << 4);

        case DeviceInfoPushType.qq:
          item1 += (1 << 3);

        case DeviceInfoPushType.weibo:
          item1 += (1 << 2);

        case DeviceInfoPushType.facebook:
          item1 += (1 << 1);

        case DeviceInfoPushType.twitter:
          item1 += (1 << 0);

        //------------------------------------

        case DeviceInfoPushType.messenger:
          item2 += (1 << 7);

        case DeviceInfoPushType.whatsAPP:
          item2 += (1 << 6);

        case DeviceInfoPushType.linkedIn:
          item2 += (1 << 5);

        case DeviceInfoPushType.instagram:
          item2 += (1 << 4);

        case DeviceInfoPushType.skype:
          item2 += (1 << 3);

        case DeviceInfoPushType.line:
          item2 += (1 << 2);

        case DeviceInfoPushType.snapchat:
          item2 += (1 << 1);

        case DeviceInfoPushType.telegram:
          item2 += (1 << 0);

        //------------------------------------
        case DeviceInfoPushType.other:
          item3 += (1 << 0);

        case DeviceInfoPushType.viber:
          item3 += (1 << 1);

        case DeviceInfoPushType.zoom:
          item3 += (1 << 2);

        case DeviceInfoPushType.tiktok:
          item3 += (1 << 3);

        case DeviceInfoPushType.kaKaoTalk:
          item3 += (1 << 4);
      }
    }

    final info = await methodChannel.invokeMethod<Map>(
        'setDeviceInfoPush', [isEnable ? 1 : 0, item1, item2, item3]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Timed task
  @override
  Future<PluginResponse?> setDevicePeriodicReminderTask(
      DevicePeriodicReminderType reminderType,
      bool isEnable,
      int startHour,
      int startMinute,
      int endHour,
      int endMinute,
      int interval,
      Set<int> repeat,
      String content) async {
    int repeatValue = 0;
    for (var element in repeat) {
      repeatValue += element;
    }

    if (isEnable) {
      repeatValue += 0x80;
    }

    final info =
        await methodChannel.invokeMethod<Map>('setDevicePeriodicReminderTask', [
      reminderType.index,
      startHour,
      startMinute,
      endHour,
      endMinute,
      interval,
      repeatValue,
      content,
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Restore the factory settings
  @override
  Future<PluginResponse?> restoreFactorySettings() async {
    final info =
        await methodChannel.invokeMethod<Map>('restoreFactorySettings');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Send the menstrual cycle
  @override
  Future<PluginResponse?> sendDeviceMenstrualCycle(
      int time, int duration, int cycle) async {
    final info = await methodChannel
        .invokeMethod<Map>('sendDeviceMenstrualCycle', [time, duration, cycle]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Send the phone's UUID
  @override
  Future<PluginResponse?> sendPhoneUUIDToDevice(String content) async {
    final info =
        await methodChannel.invokeMethod<Map>('sendPhoneUUIDToDevice', content);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Find the device
  @override
  Future<PluginResponse?> findDevice(
      {int remindCount = 5, int remindInterval = 1}) async {
    final info = await methodChannel
        .invokeMethod<Map>('findDevice', [remindCount, remindInterval]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Shut down, reset
  @override
  Future<PluginResponse?> deviceSystemOperator(
      DeviceSystemOperator operator) async {
    final info = await methodChannel.invokeMethod<Map>(
        'deviceSystemOperator', operator.index + 1);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Blood pressure calibration
  @override
  Future<PluginResponse?> bloodPressureCalibration(
      int systolicBloodPressure, int diastolicBloodPressure) async {
    final info = await methodChannel.invokeMethod<Map>(
        'bloodPressureCalibration',
        [systolicBloodPressure, diastolicBloodPressure]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Temperature calibration
  @override
  Future<PluginResponse?> temperatureCalibration() async {
    final info =
        await methodChannel.invokeMethod<Map>('temperatureCalibration');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Blood glucose calibration
  @override
  Future<PluginResponse?> bloodGlucoseCalibration(
      DeviceBloodGlucoseCalibrationaMode mode, String value) async {
    int intValue = 0;
    int floatValue = 0;

    if (value.contains(".")) {
      final tem = value.split(".");
      intValue = num.parse(tem.first).toInt();
      floatValue = num.parse(tem.last).toInt();
    } else {
      intValue = num.parse(value).toInt();
    }

    final info = await methodChannel.invokeMethod<Map>(
        'bloodGlucoseCalibration', [mode.index, intValue, floatValue]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Today's weather
  @override
  Future<PluginResponse?> sendTodayWeather(
      DeviceWeatherType weatherType,
      int lowestTemperature,
      int highestTemperature,
      int realTimeTemperature) async {
    final info = await methodChannel.invokeMethod<Map>('sendTodayWeather', [
      weatherType.index,
      lowestTemperature,
      highestTemperature,
      realTimeTemperature
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Waveform data upload
  @override
  Future<PluginResponse?> waveDataUpload(
      YCWaveUploadState state, YCWaveDataType dataType) async {
    final info = await methodChannel
        .invokeMethod<Map>('waveDataUpload', [state.index, dataType.index]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Tomorrow's weather
  @override
  Future<PluginResponse?> sendTomorrowWeather(
      DeviceWeatherType weatherType,
      int lowestTemperature,
      int highestTemperature,
      int realTimeTemperature) async {
    final info = await methodChannel.invokeMethod<Map>('sendTomorrowWeather', [
      weatherType.index,
      lowestTemperature,
      highestTemperature,
      realTimeTemperature
    ]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Uric acid calibration
  @override
  Future<PluginResponse?> uricAcidCalibration(int uricAcid) async {
    final info =
        await methodChannel.invokeMethod<Map>('uricAcidCalibration', uricAcid);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Blood lipid calibration
  @override
  Future<PluginResponse?> bloodFatCalibration(String cholesterol) async {
    final info = await methodChannel.invokeMethod<Map>(
        'bloodFatCalibration', cholesterol);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Message push (Android)
  @override
  Future<PluginResponse?> appPushNotifications(
      AndroidDevicePushNotificationType type,
      String title,
      String contents) async {
    if (Platform.isIOS) {
      return PluginResponse(PluginState.unavailable, null);
    }

    final info = await methodChannel.invokeMethod<Map>(
        'appPushNotifications', [type.index, title, contents]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Send a business card
  @override
  Future<PluginResponse?> sendBusinessCard(int type, String contents) async {
    final info = await methodChannel
        .invokeMethod<Map>('sendBusinessCard', [type, contents]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// Query a business card
  @override
  Future<PluginResponse?> queryBusinessCard(int type) async {
    final info =
        await methodChannel.invokeMethod<Map>('queryBusinessCard', type);

    final int statusCode = info?["code"];
    final String contents = info?["data"];

    return PluginResponse(statusCode, contents);
  }

  /// The device leaves sleep
  @override
  Future<PluginResponse?> sendDeviceQuiteSleep() async {
    final info = await methodChannel.invokeMethod<Map>('sendDeviceQuiteSleep');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, "");
  }

  /// Photo
  @override
  Future<PluginResponse?> appControlTakePhoto(bool isEnable) async {
    final info =
        await methodChannel.invokeMethod<Map>('appControlTakePhoto', isEnable);

    final int statusCode = info?["code"];
    final String contents = info?["data"];

    return PluginResponse(statusCode, contents);
  }

  @override
  Future<PluginResponse?> appControlSport(
      DeviceSportState state, int sportType) async {
    final info = await methodChannel
        .invokeMethod<Map>('appControlSport', [state.index, sportType]);

    final int statusCode = info?["code"];
    final String contents = info?["data"];

    return PluginResponse(statusCode, contents);
  }

  /// Measurement type
  @override
  Future<PluginResponse?> appControlMeasureHealthData(bool isEnable,
      DeviceAppControlMeasureHealthDataType healthDataType) async {
    final info = await methodChannel.invokeMethod<Map>(
        'appControlMeasureHealthData',
        [isEnable ? 1 : 0, healthDataType.index]);
    debugPrint("Measurement returned $info");
    final int statusCode = info?["code"];
    final String contents = info?["data"];
    debugPrint("Status code: $statusCode, measurement returned $info");
    return PluginResponse(statusCode, contents);
  }

  /// Control the upload of real-time data
  @override
  Future<PluginResponse?> realTimeDataUpload(
      bool isEnable, DeviceRealTimeDataType dataType) async {
    final info = await methodChannel
        .invokeMethod<Map>('realTimeDataUpload', [isEnable, dataType.index]);

    final int statusCode = info?["code"];
    final String contents = info?["data"];

    return PluginResponse(statusCode, contents);
  }

  /// Start an ECG measurement
  @override
  Future<PluginResponse?> startECGMeasurement() async {
    final info = await methodChannel.invokeMethod<Map>('startECGMeasurement');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  /// End the ECG measurement
  @override
  Future<PluginResponse?> stopECGMeasurement() async {
    final info = await methodChannel.invokeMethod<Map>('stopECGMeasurement');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, null);
  }

  @override
  Future<PluginResponse<DeviceECGResult>?> getECGResult() async {
    final info = await methodChannel.invokeMethod<Map>('getECGResult');

    final int statusCode = info?["code"] ?? PluginState.failed;
    final data = info?["data"];

    // The on-device AI diagnosis is asynchronous: until it is ready the native
    // side returns an empty string for `data`. Guard the cast and return null
    // (PluginResponse.data is non-nullable) so callers simply retry instead of
    // catching a cast exception.
    if (data is! Map) {
      return null;
    }

    final result = DeviceECGResult.fromMap(data);

    return PluginResponse(statusCode, result);
  }

  // MARK: - ECG history

  /// Query the basic information
  @override
  Future<PluginResponse?> queryCollectDataBasicInfo(
      DeviceCollectDataType type) async {
    final info = await methodChannel.invokeMethod<Map>(
        'queryCollectDataBasicInfo', type.index);

    final int statusCode = info?["code"];
    final data = info?["data"];

    return PluginResponse(statusCode, data);
  }

  /// 1. Set the real-time sample rate
  /// - Parameters:
  ///   - type: data type (index of YCQuerySampleRateType)
  ///   - sampleRate: sample rate (fits in 4 bytes)
  @override
  Future<PluginResponse?> appConfigureSampleRate(
      int type, int sampleRate) async {
    final result = await methodChannel.invokeMethod<Map>(
      'appConfigureSampleRate',
      [type, sampleRate], // Pass the arguments in order: type index, sample rate
    );

    final int statusCode = result?["code"] ?? -1;
    final data = result?["data"];

    return PluginResponse(statusCode, data);
  }

  /// 2. Set the real-time PPG parameters
  /// - Parameters:
  ///   - ledCombination: list of LED combinations (indexes of YCUsedLedCombinationType)
  ///   - proximityLed: proximity detection LED type (index of YCProximityDetectionLedType)
  ///   - redLightPdCombination: list of PD combinations for red light
  ///   - infraredLightPdCombination: list of PD combinations for infrared light
  ///   - greenLightPdCombination: list of PD combinations for green light
  ///   - redLightLedCombination: list of LED combinations for red light
  ///   - infraredLightLedCombination: list of LED combinations for infrared light
  ///   - greenLightLedCombination: list of LED combinations for green light
  @override
  Future<PluginResponse?> appConfigureRealTimePpg(
    List<int> ledCombination,
    int proximityLed,
    List<int> redLightPdCombination,
    List<int> infraredLightPdCombination,
    List<int> greenLightPdCombination,
    List<int> redLightLedCombination,
    List<int> infraredLightLedCombination,
    List<int> greenLightLedCombination,
  ) async {
    final result = await methodChannel.invokeMethod<Map>(
      'appConfigureRealTimePpg',
      [
        ledCombination,
        proximityLed,
        redLightPdCombination,
        infraredLightPdCombination,
        greenLightPdCombination,
        redLightLedCombination,
        infraredLightLedCombination,
        greenLightLedCombination,
      ], // Pass the 8 arguments in order
    );

    final int statusCode = result?["code"] ?? -1;
    final data = result?["data"];

    return PluginResponse(statusCode, data);
  }

  /// 3. Query the MEMS sensor configuration
  @override
  Future<PluginResponse?> appQueryMems() async {
    final result = await methodChannel.invokeMethod<Map>(
      'appQueryMems',
      null, // No arguments
    );

    final int statusCode = result?["code"] ?? -1;
    final data = result?["data"]; // On success, returns a list of sensor type indexes

    return PluginResponse(statusCode, data);
  }

  /// 4. Turn MEMS sensors on or off
  /// - Parameters:
  ///   - onOff: the switch (0 = off, anything else = on)
  ///   - types: list of sensor types (indexes of YCMEMSSensorType)
  @override
  Future<PluginResponse?> appMemsSwitch(bool onOff, List<int> types) async {
    final result = await methodChannel.invokeMethod<Map>(
      'appMemsSwitch',
      [onOff, types], // Pass the arguments in order: switch, list of sensor types
    );

    final int statusCode = result?["code"] ?? -1;
    final data = result?["data"];

    return PluginResponse(statusCode, data);
  }

  /// Query the information
  @override
  Future<PluginResponse?> queryCollectDataInfo(
      DeviceCollectDataType type, int index) async {
    final info = await methodChannel
        .invokeMethod<Map>('queryCollectDataInfo', [type.index, index]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, "");
  }

  /// Delete
  @override
  Future<PluginResponse?> deleteCollectData(
      DeviceCollectDataType type, int index) async {
    final info = await methodChannel
        .invokeMethod<Map>('deleteCollectData', [type.index, index]);

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, "");
  }

  /// Start speech recognition
  @override
  Future<PluginResponse?> startSpeechRecognition() async {
    final info =
        await methodChannel.invokeMethod<Map>('startSpeechRecognition');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, "");
  }

  /// End speech recognition
  @override
  Future<PluginResponse?> stopSpeechRecognition() async {
    final info = await methodChannel.invokeMethod<Map>('stopSpeechRecognition');

    final int statusCode = info?["code"];

    return PluginResponse(statusCode, "");
  }

  /// Firmware upgrade
  @override
  Future<void> deviceUpgrade(DeviceMcuPlatform mcuPlatform,
      String firmwareAbsolutePath, OTAProcessCallback processCallBack) async {
    _otaCallback = processCallBack;

    await methodChannel.invokeMethod(
        'deviceUpgrade', [mcuPlatform.index, firmwareAbsolutePath]);
  }

  /// Query the watch faces
  @override
  Future<PluginResponse<List<DeviceWatchInfo>>?> queryWatchFaceInfo() async {
    final result = await methodChannel.invokeMapMethod("queryWatchFaceInfo");

    final int statusCode = result?["code"];
    final data = result?["data"] as List;

    List<DeviceWatchInfo> list = [];

    for (var element in data) {
      final dial = DeviceWatchInfo.fromMap(element);
      list.add(dial);
    }

    return PluginResponse(statusCode, list);
  }

  /// Switch the watch face
  @override
  Future<PluginResponse?> changeWatchFace(int dialID) async {
    final result =
        await methodChannel.invokeMapMethod("changeWatchFace", dialID);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Delete a watch face
  @override
  Future<PluginResponse?> deleteWatchFace(int dialID) async {
    final result =
        await methodChannel.invokeMapMethod("deleteWatchFace", dialID);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Download a watch face
  @override
  Future<PluginResponse?> installWatchFace(
      bool isEnable,
      int dialID,
      int blockCount,
      int dialVersion,
      String filePath,
      ProcessCallback processCallback) async {
    _otaCallback = processCallback;

    final result = await methodChannel.invokeMapMethod("installWatchFace",
        [isEnable, dialID, blockCount, dialVersion, filePath]);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Query the thumbnail's information
  @override
  Future<PluginResponse<DeviceCustomWatchFaceDataInfo>?>
      queryDeviceCustomWatchFaceInfo(String filePath) async {
    final result = await methodChannel.invokeMapMethod(
        "queryDeviceCustomWatchFaceInfo", filePath);
    final int statusCode = result?["code"];
    final map = result?["data"];
    final info = DeviceCustomWatchFaceDataInfo.fromMap(map);

    return PluginResponse(statusCode, info);
  }

  /// Install a custom watch face
  @override
  Future<PluginResponse>? installCustomWatchFace(
      int dialID,
      String filePath,
      String backgroundImage,
      String thumbnail,
      int timeX,
      int timeY,
      int redColor,
      int greenColor,
      int blueColor,
      ProcessCallback processCallback) async {
    _otaCallback = processCallback;
    final result =
        await methodChannel.invokeMapMethod("installCustomWatchFace", [
      dialID,
      filePath,
      backgroundImage,
      thumbnail,
      timeX,
      timeY,
      redColor,
      greenColor,
      blueColor
    ]);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Switch the JieLi watch face
  @override
  Future<PluginResponse?> changeJieLiWatchFace(String watchName) async {
    final result =
        await methodChannel.invokeMapMethod("changeJieLiWatchFace", watchName);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Delete a JieLi watch face
  @override
  Future<PluginResponse?> deleteJieLiWatchFace(String watchName) async {
    final result =
        await methodChannel.invokeMapMethod("deleteJieLiWatchFace", watchName);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Download a JieLi watch face
  @override
  Future<PluginResponse?> installJieLiWatchFace(String watchName,
      String filePath, ProcessCallback processCallback) async {
    _otaCallback = processCallback;

    final result = await methodChannel
        .invokeMapMethod("installJieLiWatchFace", [watchName, filePath]);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Query the device's information
  @override
  Future<PluginResponse<DeviceDisplayParametersInfo>?>
      queryDeviceDisplayParametersInfo() async {
    final result =
        await methodChannel.invokeMapMethod("queryDeviceDisplayParametersInfo");
    final int statusCode = result?["code"];
    final map = result?["data"];
    final info = DeviceDisplayParametersInfo.fromMap(map);
    return PluginResponse(statusCode, info);
  }

  /// Install a custom JieLi watch face
  @override
  Future<PluginResponse?> installJieLiCustomWatchFace(
      String watchName,
      String backgroundPath,
      String thumbnailPath,
      DeviceWatchFaceTimePosition timePosition,
      int timeTextColor,
      DeviceDisplayParametersInfo info,
      ProcessCallback processCallback) async {
    _otaCallback = processCallback;

    final result =
        await methodChannel.invokeMapMethod("installJieLiCustomWatchFace", [
      watchName,
      backgroundPath,
      info.widthPixels,
      info.heightPixels,
      info.filletRadiusPixels,
      thumbnailPath,
      info.thumbnailWidthPixels,
      info.thumbnailHeightPixels,
      info.thumbnailRadiusPixels,
      timePosition.index + 1,
      timeTextColor
    ]);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Query the JieLi contacts
  @override
  Future<PluginResponse<List<DeviceContactInfo>>?>
      queryJieLiDeviceContacts() async {
    final result =
        await methodChannel.invokeMapMethod("queryJieLiDeviceContacts");
    final int statusCode = result?["code"];
    final data = result?["data"] as List;

    List<DeviceContactInfo> items = [];

    for (var element in data) {
      final item = DeviceContactInfo(element["name"], element["phone"]);
      items.add(item);
    }

    return PluginResponse(statusCode, items);
  }

  /// Update the JieLi contacts
  @override
  Future<PluginResponse?> updateJieLiDeviceContacts(
      List<DeviceContactInfo> items) async {
    if (items.length > 10) {
      return PluginResponse(PluginState.failed, "Contact number limit");
    }

    var jsonData = [];
    for (var element in items) {
      jsonData.add(element.toJson());
    }

    final result = await methodChannel.invokeMapMethod(
        "updateJieLiDeviceContacts", jsonData);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Update the contacts
  @override
  Future<PluginResponse?> updateDeviceContacts(
      List<DeviceContactInfo> items) async {
    if (items.length > 30) {
      return PluginResponse(PluginState.failed, "Contact number limit");
    }

    var jsonData = [];
    for (var element in items) {
      jsonData.add(element.toJson());
    }

    final result =
        await methodChannel.invokeMapMethod("updateDeviceContacts", jsonData);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  /// Get the log files
  @override
  Future<PluginResponse?> getLogFilePath(LoggerType logType) async {
    if (logType == LoggerType.appSdkLog) {
      final result = await methodChannel.invokeMapMethod("getLogFilePath");
      // print("Result $result");
      final int statusCode = result?["code"];
      final String filePath = result?["data"];
      return PluginResponse(statusCode, filePath);
    } else if (logType == LoggerType.jlDeviceLog) {
      final result =
          await methodChannel.invokeMapMethod("getJLDeviceLogFilePath");
      final int statusCode = result?["code"];
      final String filePath = result?["data"];
      return PluginResponse(statusCode, filePath);
    } else if (logType == LoggerType.deviceLog) {
      final result =
          await methodChannel.invokeMapMethod("getDeviceLogFilePath");
      final int statusCode = result?["code"];
      final String data = result?["data"];
      return PluginResponse(statusCode, data);
    }
    return null;
  }

  /// Clear the log files
  @override
  Future<PluginResponse?> clearSDKLog() async {
    final result = await methodChannel.invokeMapMethod("clearSDKLog");
    final int statusCode = result?["code"];
    final String data = result?["data"];
    return PluginResponse(statusCode, data);
  }

  @override
  Future<PluginResponse?> shareLogFile() async {
    final result = await methodChannel.invokeMapMethod("shareLogFile");
    final int statusCode = result?["code"];
    final String data = result?["data"];
    return PluginResponse(statusCode, data);
  }

  @override
  Future<PluginResponse?> settingGetAllAlarm() async {
    final result = await methodChannel.invokeMapMethod("settingGetAllAlarm");
    // final Map map = info?["data"];
    // return PluginResponse(0, map);
    List list = [];
    final data = result?["data"] as List;
    print("settingGetAllAlarm result ${data.length}");
    for (var element in data) {
      AlarmClockInfo info = AlarmClockInfo.fromJson(element as Map);
      list.add(info);
    }
    return PluginResponse(0, list);
  }

  @override
  Future<PluginResponse?> settingAddAlarm(int type, int startHour, int startMin,
      String weekRepeat, int delayTime) async {
    final result = await methodChannel.invokeMapMethod(
        "settingAddAlarm", [type, startHour, startMin, weekRepeat, delayTime]);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  @override
  Future<PluginResponse?> settingModfiyAlarm(
      int startHour,
      int startMin,
      int newType,
      int newStartHour,
      int newStartMin,
      String newWeekRepeat,
      int newDelayTime) async {
    final result = await methodChannel.invokeMapMethod("settingModfiyAlarm", [
      startHour,
      startMin,
      newType,
      newStartHour,
      newStartMin,
      newWeekRepeat,
      newDelayTime
    ]);
    final int statusCode = result?["code"];
    return PluginResponse(statusCode, "");
  }

  @override
  Future<PluginResponse?> updateCallAlerts(bool isAlerts) async {
    final result =
        await methodChannel.invokeMapMethod("updateCallAlerts", [isAlerts]);
    return PluginResponse(0, "");
  }

  @override
  Future<PluginResponse?> shutdown() async {
    final result = await methodChannel.invokeMapMethod("shutdown");
    final int statusCode = result?["code"];
    final String data = result?["data"];
    return PluginResponse(statusCode, data);
  }

  @override
  Future<PluginResponse?> startListening() async {
    final result = await methodChannel.invokeMapMethod("startListening");
    final int statusCode = result?["code"];
    final String data = result?["data"];
    return PluginResponse(statusCode, data);
  }

  @override
  Future<PluginResponse?> settingVibrationIntensity(int level) async {
    final result = await methodChannel.invokeMapMethod("startListening", level);
    final int statusCode = result?["code"];
    final String data = result?["data"];
    return PluginResponse(statusCode, data);
  }
}
