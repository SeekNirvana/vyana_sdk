import 'yc_product_plugin_platform_interface.dart';

import 'dart:io';

// Export the data types
import 'yc_product_plugin_data_type.dart';
export 'yc_product_plugin_data_type.dart';
export 'yc_product_plugin_tools.dart';

/* Version */
const String PLUGIN_VERION = "0.0.2";

class YcProductPlugin {
  /// Connect a device
  BluetoothDevice? connectedDevice;

  // Future<BluetoothDevice?> get con async {
  //   final st = await getBluetoothState();
  //   if (st != BluetoothState.connected) {
  //     return null;
  //   }
  //   return connectedDevice;
  // }

  /// Instance
  static final YcProductPlugin _instance = YcProductPlugin._init();

  /// Factory constructor
  factory YcProductPlugin() {
    return _instance;
  }

  /// Private named constructor
  YcProductPlugin._init();
}

/* Basic information */
extension PluginInfo on YcProductPlugin {
  /* Get the plugin's version */
  String getPluginVersion() {
    return PLUGIN_VERION;
  }

  /* The phone's system version */
  Future<String?> getPlatformVersion() {
    return YcProductPluginPlatform.instance.getPlatformVersion();
  }
}

// MARK: - Bluetooth
extension BleInit on YcProductPlugin {
  /// Initialize the plugin
  /// isReconnectEnable whether to reconnect
  /// isLogEnable whether to write logs
  Future<void> initPlugin(
      {bool isReconnectEnable = true, bool isLogEnable = false}) {
    return YcProductPluginPlatform.instance.initPlugin(
        isReconnectEnable: isReconnectEnable, isLogEnable: isLogEnable);
  }

  /// Set whether reconnecting is on
  /// For now this method works on iOS only
  Future<void> setReconnectEnabled({bool isReconnectEnable = true}) {
    // if (Platform.isAndroid) {
    //   throw ("Android Not Support");
    // }

    return YcProductPluginPlatform.instance
        .setReconnectEnabled(isReconnectEnable);
  }

  /// Start listening
  void onListening(void Function(dynamic event) onData) {
    return YcProductPluginPlatform.instance.onListening(onData);
  }

  /// Stop listening
  void cancelListening() {
    return YcProductPluginPlatform.instance.cancelListening();
  }

  /// Clear the queue
  Future<void> clearQueue() {
    return YcProductPluginPlatform.instance.clearQueue();
  }

  /// Reset pairing
  Future<void> resetBond() {
    return YcProductPluginPlatform.instance.resetBond();
  }

  Future<void> exitScanDevice() {
    return YcProductPluginPlatform.instance.exitScanDevice();
  }

  /// Scan for devices
  Future<List<BluetoothDevice>?> scanDevice({int time = 6}) {
    return YcProductPluginPlatform.instance.scanDevice(time: time);
  }

  /// Stop scanning for devices
  Future<void> stopScanDevice() {
    return YcProductPluginPlatform.instance.stopScanDevice();
  }

  /// Connect a device
  Future<bool?> connectDevice(BluetoothDevice device) async {
    final result = await YcProductPluginPlatform.instance
        .connectDevice(device.deviceIdentifier);
    return result;
  }

  /// Reconnects to a saved ring without a scan.
  ///
  /// Pass what was saved when the ring was paired: [deviceIdentifier]
  /// (iOS identifier, or the MAC address on Android) and [macAddress].
  /// Android uses the MAC address, iOS the identifier.
  ///
  /// Completes once, within about 18 seconds. `true` means that ring is
  /// connected. `false` means it is not (out of range, Bluetooth off, no
  /// permission, unknown to this phone, or another ring is connected); fall
  /// back to [scanDevice] and [connectDevice].
  Future<bool> reconnectDevice(
      {String? deviceIdentifier, String? macAddress}) {
    return YcProductPluginPlatform.instance.reconnectDevice(
        deviceIdentifier: deviceIdentifier, macAddress: macAddress);
  }

  /// Disconnected
  Future<bool?> disconnectDevice() async {
    final result = await YcProductPluginPlatform.instance
        .disconnectDevice(deviceIdentifier: "");

    if (result == true) {
      connectedDevice = null;
    }

    return result;
  }

  /// Get the Bluetooth state. Compare the return value with BluetoothState
  Future<int?> getBluetoothState() {
    return YcProductPluginPlatform.instance.getBluetoothState();
  }

  /// Get the device's feature list
  Future<DeviceFeature?> getDeviceFeature({BluetoothDevice? device}) async {
    final currentDeviceFeature =
        await YcProductPluginPlatform.instance.getDeviceFeature();
    connectedDevice?.deviceFeature = currentDeviceFeature;
    return currentDeviceFeature;
  }
}

// MARK: - Health data
extension HealthData on YcProductPlugin {
  /// Sync the health history
  /// healthDataType - a HealthDataType value
  /// Returns a Map {"code": PluginState, "data": list }
  Future<PluginResponse<List>?> queryDeviceHealthData(int healthDataType) {
    return YcProductPluginPlatform.instance
        .queryDeviceHealthData(healthDataType);
  }

  /// Delete the health history
  /// healthDataType - a HealthDataType value
  /// Returns a PluginState value
  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType) {
    return YcProductPluginPlatform.instance
        .deleteDeviceHealthData(healthDataType);
  }
}

// MARK: - Device information
extension QueryDeviceData on YcProductPlugin {
  /// Query the device's basic information
  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo() {
    return YcProductPluginPlatform.instance.queryDeviceBasicInfo();
  }

  /// Query the device's MAC address
  Future<PluginResponse<String>?> queryDeviceMacAddress() async {
    final value =
        await YcProductPluginPlatform.instance.queryDeviceMacAddress();
    if (value?.statusCode == PluginState.succeed) {
      connectedDevice?.macAddress = value?.data as String;
    }
    return value;
  }

  /// Query the device model
  Future<PluginResponse<String>?> queryDeviceModel(
      {BluetoothDevice? device}) async {
    final value = await YcProductPluginPlatform.instance.queryDeviceModel();
    if (value?.statusCode == PluginState.succeed) {
      connectedDevice?.deviceModel = value?.data as String;
    }
    return value;
  }

  /// Query the device's platform
  Future<PluginResponse<DeviceMcuPlatform>?> queryDeviceMCU(
      {BluetoothDevice? device}) async {
    final value = await YcProductPluginPlatform.instance.queryDeviceMCU();
    if (value?.statusCode == PluginState.succeed) {
      connectedDevice?.mcuPlatform = value?.data;
    }
    return value;
  }
}

// MARK: - Device settings
extension SetDeviceData on YcProductPlugin {
  /// Set the time (to the phone's time)
  Future<PluginResponse?> setDeviceSyncPhoneTime() {
    return YcProductPluginPlatform.instance.setDeviceSyncPhoneTime();
  }

  /// Set the step goal
  Future<PluginResponse?> setDeviceStepGoal(int step) {
    return YcProductPluginPlatform.instance.setDeviceStepGoal(step);
  }

  /// Set the sleep goal
  Future<PluginResponse?> setDeviceSleepGoal(int hour, int minute) {
    return YcProductPluginPlatform.instance.setDeviceSleepGoal(hour, minute);
  }

  /// Set the user information
  Future<PluginResponse?> setDeviceUserInfo(
      int height, int weight, int age, DeviceUserGender gender) {
    return YcProductPluginPlatform.instance
        .setDeviceUserInfo(height, weight, age, gender);
  }

  /// Skin color setting
  Future<PluginResponse?> setDeviceSkinColor(
      {DeviceSkinColorLevel level = DeviceSkinColorLevel.yellow}) {
    return YcProductPluginPlatform.instance.setDeviceSkinColor(level: level);
  }

  /// Set the units
  Future<PluginResponse?> setDeviceUnit(
      {DeviceDistanceUnit distance = DeviceDistanceUnit.km,
      DeviceWeightUnit weight = DeviceWeightUnit.kg,
      DeviceTemperatureUnit temperature = DeviceTemperatureUnit.celsius,
      DeviceTimeFormat timeFormat = DeviceTimeFormat.h24,
      DeviceBloodGlucoseOrBloodFatUnit bloodGlucoseOrBloodFat =
          DeviceBloodGlucoseOrBloodFatUnit.millimolePerLiter,
      DeviceUricAcidUnit uricAcid = DeviceUricAcidUnit.microMolePerLiter}) {
    return YcProductPluginPlatform.instance.setDeviceUnit(
        distance: distance,
        weight: weight,
        temperature: temperature,
        timeFormat: timeFormat,
        bloodGlucoseOrBloodFat: bloodGlucoseOrBloodFat,
        uricAcid: uricAcid);
  }

  /// Anti-loss setting
  Future<PluginResponse?> setDeviceAntiLost(bool isEnable) {
    return YcProductPluginPlatform.instance.setDeviceAntiLost(isEnable);
  }

  /// Set do not disturb
  Future<PluginResponse?> setDeviceNotDisturb(bool isEnable, int startHour,
      int startMinute, int endHour, int endMinute) {
    return YcProductPluginPlatform.instance.setDeviceNotDisturb(
        isEnable, startHour, startMinute, endHour, endMinute);
  }

  /// Set the language
  /// language - DeviceLanguageType
  Future<PluginResponse?> setDeviceLanguage(int language) {
    return YcProductPluginPlatform.instance.setDeviceLanguage(language);
  }

  /// Sedentary reminder
  /// isEnable whether it is on
  /// startXXX start time
  /// endXXX  end time
  /// interval 15 to 60 minutes; other values cannot be used
  /// repeat the days of the week, as DeviceWeekDay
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
      Set<int> repeat) {
    return YcProductPluginPlatform.instance.setDeviceSedentary(
        isEnable,
        startHour1,
        startMinute1,
        endHour1,
        endMinute1,
        startHour2,
        startMinute2,
        endHour2,
        endMinute2,
        interval,
        repeat);
  }

  /// Left or right hand
  Future<PluginResponse?> setDeviceWearingPosition(
      DeviceWearingPositionType wearingPosition) {
    return YcProductPluginPlatform.instance
        .setDeviceWearingPosition(wearingPosition);
  }

  /// The phone's system
  Future<PluginResponse?> setPhoneSystemInfo() {
    return YcProductPluginPlatform.instance.setPhoneSystemInfo();
  }

  /// Notification switch (ANCS)
  /// items - DeviceInfoPushType members
  Future<PluginResponse?> setDeviceInfoPush(
      bool isEnable, Set<DeviceInfoPushType> items) {
    return YcProductPluginPlatform.instance.setDeviceInfoPush(isEnable, items);
  }

  /// Health monitoring (heart rate monitoring)
  /// isEnable - on or off
  /// interval - 1 ~ 60 min
  Future<PluginResponse?> setDeviceHealthMonitoringMode(
      {bool isEnable = true, int interval = 60}) {
    return YcProductPluginPlatform.instance
        .setDeviceHealthMonitoringMode(isEnable: isEnable, interval: interval);
  }

  @Deprecated("Use setDeviceHealthMonitoringMode")

  /// Temperature monitoring
  Future<PluginResponse?> setDeviceTemperatureMonitoringMode(
      {bool isEnable = true, int interval = 60}) {
    return YcProductPluginPlatform.instance.setDeviceTemperatureMonitoringMode(
        isEnable: isEnable, interval: interval);
  }

  /// Heart rate alarm
  Future<PluginResponse?> setDeviceHeartRateAlarm(
      {bool isEnable = true, int maxHeartRate = 100, int minHeartRate = 30}) {
    return YcProductPluginPlatform.instance.setDeviceHeartRateAlarm(
        isEnable: isEnable,
        maxHeartRate: maxHeartRate,
        minHeartRate: minHeartRate);
  }

  /// Blood pressure alarm
  Future<PluginResponse?> setDeviceBloodPressureAlarm(
      bool isEnable,
      int maximumSystolicBloodPressure,
      int maximumDiastolicBloodPressure,
      int minimumSystolicBloodPressure,
      int minimumDiastolicBloodPressure) {
    return YcProductPluginPlatform.instance.setDeviceBloodPressureAlarm(
        isEnable,
        maximumSystolicBloodPressure,
        maximumDiastolicBloodPressure,
        minimumSystolicBloodPressure,
        minimumDiastolicBloodPressure);
  }

  /// Blood oxygen alarm
  Future<PluginResponse?> setDeviceBloodOxygenAlarm(
      {bool isEnable = true, int minimum = 90}) {
    return YcProductPluginPlatform.instance
        .setDeviceBloodOxygenAlarm(isEnable: isEnable, minimum: minimum);
  }

  /// Respiratory rate alarm
  Future<PluginResponse?> setDeviceRespirationRateAlarm(
      bool isEnable, int maximum, int minimum) {
    return YcProductPluginPlatform.instance
        .setDeviceRespirationRateAlarm(isEnable, maximum, minimum);
  }

  /// Temperature alarm
  Future<PluginResponse?> setDeviceTemperatureAlarm(
      bool isEnable, String maximumTemperature, String minimumTemperature) {
    return YcProductPluginPlatform.instance.setDeviceTemperatureAlarm(
        isEnable, maximumTemperature, minimumTemperature);
  }

  /// Get the theme
  Future<PluginResponse<DeviceThemeInfo>?> queryDeviceTheme() {
    return YcProductPluginPlatform.instance.queryDeviceTheme();
  }

  /// Set the theme
  Future<PluginResponse?> setDeviceTheme(int index) {
    return YcProductPluginPlatform.instance.setDeviceTheme(index);
  }

  /// Set the time of the sleep reminder
  Future<PluginResponse?> setDeviceSleepReminder(
      bool isEnable, int hour, int minute, Set<int> repeat) {
    return YcProductPluginPlatform.instance
        .setDeviceSleepReminder(isEnable, hour, minute, repeat);
  }

  /// Raise the wrist to wake the screen
  Future<PluginResponse?> setDeviceWristBrightScreen(bool isEnable) {
    return YcProductPluginPlatform.instance
        .setDeviceWristBrightScreen(isEnable);
  }

  /// Brightness setting
  Future<PluginResponse?> setDeviceDisplayBrightness(
      DeviceDisplayBrightnessLevel level) {
    return YcProductPluginPlatform.instance.setDeviceDisplayBrightness(level);
  }

  /// Set a timed task
  Future<PluginResponse?> setDevicePeriodicReminderTask(
      DevicePeriodicReminderType reminderType,
      bool isEnable,
      int startHour,
      int startMinute,
      int endHour,
      int endMinute,
      int interval,
      Set<int> repeat,
      {String content = ""}) {
    return YcProductPluginPlatform.instance.setDevicePeriodicReminderTask(
        reminderType,
        isEnable,
        startHour,
        startMinute,
        endHour,
        endMinute,
        interval,
        repeat,
        content);
  }

  /// Menstrual cycle
  /// time - start time, in seconds
  /// duration - length of the period, in days
  /// cycle - length of the cycle
  Future<PluginResponse?> sendDeviceMenstrualCycle(
      int time, int duration, int cycle) {
    return YcProductPluginPlatform.instance
        .sendDeviceMenstrualCycle(time, duration, cycle);
  }

  /// Send the phone's unique UUID
  Future<PluginResponse?> sendPhoneUUIDToDevice(String content) {
    return YcProductPluginPlatform.instance.sendPhoneUUIDToDevice(content);
  }

  /// Alarms

  /// Restore the factory settings
  Future<PluginResponse?> restoreFactorySettings() {
    return YcProductPluginPlatform.instance.restoreFactorySettings();
  }
}

// MARK: - App control
extension AppControl on YcProductPlugin {
  /// Find the device
  Future<PluginResponse?> findDevice(
      {int remindCount = 5, int remindInterval = 1}) {
    return YcProductPluginPlatform.instance
        .findDevice(remindCount: remindCount, remindInterval: remindInterval);
  }

  /// Shut down, reset, restart
  Future<PluginResponse?> deviceSystemOperator(DeviceSystemOperator operator) {
    return YcProductPluginPlatform.instance.deviceSystemOperator(operator);
  }

  /// Blood pressure calibration
  Future<PluginResponse?> bloodPressureCalibration(
      int systolicBloodPressure, int diastolicBloodPressure) {
    return YcProductPluginPlatform.instance.bloodPressureCalibration(
        systolicBloodPressure, diastolicBloodPressure);
  }

  /// Temperature calibration
  Future<PluginResponse?> temperatureCalibration() {
    return YcProductPluginPlatform.instance.temperatureCalibration();
  }

  /// Blood glucose calibration
  Future<PluginResponse?> bloodGlucoseCalibration(
      DeviceBloodGlucoseCalibrationaMode mode, String value) {
    return YcProductPluginPlatform.instance
        .bloodGlucoseCalibration(mode, value);
  }

  /// Send the weather
  Future<PluginResponse?> sendTodayWeather(DeviceWeatherType weatherType,
      int lowestTemperature, int highestTemperature, int realTimeTemperature) {
    return YcProductPluginPlatform.instance.sendTodayWeather(weatherType,
        lowestTemperature, highestTemperature, realTimeTemperature);
  }

  Future<PluginResponse?> waveDataUpload(
      YCWaveUploadState state, YCWaveDataType dataType) {
    return YcProductPluginPlatform.instance.waveDataUpload(state, dataType);
  }

  /// Send tomorrow's weather
  Future<PluginResponse?> sendTomorrowWeather(DeviceWeatherType weatherType,
      int lowestTemperature, int highestTemperature, int realTimeTemperature) {
    return YcProductPluginPlatform.instance.sendTomorrowWeather(weatherType,
        lowestTemperature, highestTemperature, realTimeTemperature);
  }

  /// Uric acid calibration
  /// uricAcid - umol/L
  Future<PluginResponse?> uricAcidCalibration(int uricAcid) {
    return YcProductPluginPlatform.instance.uricAcidCalibration(uricAcid);
  }

  /// Blood lipid calibration
  /// cholesterol - in mmol/L
  Future<PluginResponse?> bloodFatCalibration(String cholesterol) {
    return YcProductPluginPlatform.instance.bloodFatCalibration(cholesterol);
  }

  /// Message push
  Future<PluginResponse?> appPushNotifications(
      AndroidDevicePushNotificationType type, String title, String contents) {
    return YcProductPluginPlatform.instance
        .appPushNotifications(type, title, contents);
  }

  /// Send a business card
  /// type - DeviceBusinessCardType
  Future<PluginResponse?> sendBusinessCard(int type, String contents) {
    return YcProductPluginPlatform.instance.sendBusinessCard(type, contents);
  }

  /// The device leaves sleep
  Future<PluginResponse?> sendDeviceQuiteSleep() {
    return YcProductPluginPlatform.instance.sendDeviceQuiteSleep();
  }

  /// Query a business card
  /// type - DeviceBusinessCardType
  Future<PluginResponse?> queryBusinessCard(int type) {
    return YcProductPluginPlatform.instance.queryBusinessCard(type);
  }

  /// Make the device enter or leave photo mode
  Future<PluginResponse?> appControlTakePhoto(bool isEnable) {
    return YcProductPluginPlatform.instance.appControlTakePhoto(isEnable);
  }

  /// Control a sport
  Future<PluginResponse?> appControlSport(
      DeviceSportState state, int sportType) {
    return YcProductPluginPlatform.instance.appControlSport(state, sportType);
  }

  /// Measurement type
  Future<PluginResponse?> appControlMeasureHealthData(
      bool isEnable, DeviceAppControlMeasureHealthDataType healthDataType) {
    return YcProductPluginPlatform.instance
        .appControlMeasureHealthData(isEnable, healthDataType);
  }

  /// Start an ECG measurement
  Future<PluginResponse?> startECGMeasurement() {
    return YcProductPluginPlatform.instance.startECGMeasurement();
  }

  /// End the ECG measurement
  Future<PluginResponse?> stopECGMeasurement() {
    return YcProductPluginPlatform.instance.stopECGMeasurement();
  }

  /// Get the ECG result
  Future<PluginResponse<DeviceECGResult>?> getECGResult() {
    return YcProductPluginPlatform.instance.getECGResult();
  }

  /// Control the upload of real-time data
  Future<PluginResponse?> realTimeDataUpload(bool isEnable,
      {DeviceRealTimeDataType dataType = DeviceRealTimeDataType.step}) {
    return YcProductPluginPlatform.instance
        .realTimeDataUpload(isEnable, dataType);
  }

  /// Set the real-time sample rate
  Future<PluginResponse?> appConfigureSampleRate(
      int dataType, int samplingRate) {
    return YcProductPluginPlatform.instance
        .appConfigureSampleRate(dataType, samplingRate);
  }

  /// Set the real-time PPG parameters
  Future<PluginResponse?> appConfigureRealTimePpg(
      List<int> ledCombination, // 1. List of LED combinations (rawValue of YCUsedLedCombinationType)
      //    Types: case usedLedGreen   = 1  // LED used: green
      //         case usedLedRed     = 2  // LED used: red
      //         case usedLedInfrared = 4  // LED used: infrared
      int proximityLed, // 2. Proximity detection LED (rawValue of YCProximityDetectionLedType)
      //    Types: case proximityLedGreen   = 1  // Proximity detection LED: green
      //         case proximityLedRed     = 2  // Proximity detection LED: red
      //         case proximityLedInfrared = 4  // Proximity detection LED: infrared
      List<int>
          redPdCombination, // 3. List of PD combinations for the red channel (rawValue of YCRedChannelPdCombinationType)
      //    Types: case redChannelPd0 = 1    // Red channel, PD0
      //         case redChannelPd1 = 2    // Red channel, PD1
      //         case redChannelPd2 = 4    // Red channel, PD2
      //         case redChannelPd3 = 8    // Red channel, PD3
      //         case redChannelPd4 = 16   // Red channel, PD4
      //         case redChannelPd5 = 32   // Red channel, PD5
      //         case redChannelPd6 = 64   // Red channel, PD6
      //         case redChannelPd7 = 128  // Red channel, PD7
      List<int>
          infraredPdCombination, // 4. List of PD combinations for the infrared channel (rawValue of YCInfraredChannelPdCombinationType)
      //    Types: case infraredChannelPd0 = 1    // Infrared channel, PD0
      //         case infraredChannelPd1 = 2    // Infrared channel, PD1
      //         case infraredChannelPd2 = 4    // Infrared channel, PD2
      //         case infraredChannelPd3 = 8    // Infrared channel, PD3
      //         case infraredChannelPd4 = 16   // Infrared channel, PD4
      //         case infraredChannelPd5 = 32   // Infrared channel, PD5
      //         case infraredChannelPd6 = 64   // Infrared channel, PD6
      //         case infraredChannelPd7 = 128  // Infrared channel, PD7
      List<int>
          greenPdCombination, // 5. List of PD combinations for the green channel (rawValue of YCGreenChannelPdCombinationType)
      //    Types: case greenChannelPd0 = 1    // Green channel, PD0
      //         case greenChannelPd1 = 2    // Green channel, PD1
      //         case greenChannelPd2 = 4    // Green channel, PD2
      //         case greenChannelPd3 = 8    // Green channel, PD3
      //         case greenChannelPd4 = 16   // Green channel, PD4
      //         case greenChannelPd5 = 32   // Green channel, PD5
      //         case greenChannelPd6 = 64   // Green channel, PD6
      //         case greenChannelPd7 = 128  // Green channel, PD7
      List<int>
          redLedCombination, // 6. List of LED combinations for the red channel (rawValue of YCRedChannelLedCombinationType)
      //    Types: case redChannelLed0 = 1    // Red channel, LED0
      //         case redChannelLed1 = 2    // Red channel, LED1
      //         case redChannelLed2 = 4    // Red channel, LED2
      //         case redChannelLed3 = 8    // Red channel, LED3
      //         case redChannelLed4 = 16   // Red channel, LED4
      //         case redChannelLed5 = 32   // Red channel, LED5
      //         case redChannelLed6 = 64   // Red channel, LED6
      //         case redChannelLed7 = 128  // Red channel, LED7
      List<int>
          infraredLedCombination, // 7. List of LED combinations for the infrared channel (rawValue of YCInfraredChannelLedCombinationType)
      //    Types: case infraredChannelLed0 = 1    // Infrared channel, LED0
      //         case infraredChannelLed1 = 2    // Infrared channel, LED1
      //         case infraredChannelLed2 = 4    // Infrared channel, LED2
      //         case infraredChannelLed3 = 8    // Infrared channel, LED3
      //         case infraredChannelLed4 = 16   // Infrared channel, LED4
      //         case infraredChannelLed5 = 32   // Infrared channel, LED5
      //         case infraredChannelLed6 = 64   // Infrared channel, LED6
      //         case infraredChannelLed7 = 128  // Infrared channel, LED7
      List<int>
          greenLedCombination // 8. List of LED combinations for the green channel (rawValue of YCGreenChannelLedCombinationType)
      //    Types: case greenChannelLed0 = 1    // Green channel, LED0
      //         case greenChannelLed1 = 2    // Green channel, LED1
      //         case greenChannelLed2 = 4    // Green channel, LED2
      //         case greenChannelLed3 = 8    // Green channel, LED3
      //         case greenChannelLed4 = 16   // Green channel, LED4
      //         case greenChannelLed5 = 32   // Green channel, LED5
      //         case greenChannelLed6 = 64   // Green channel, LED6
      //         case greenChannelLed7 = 128  // Green channel, LED7
      ) {
    return YcProductPluginPlatform.instance.appConfigureRealTimePpg(
        ledCombination,
        proximityLed,
        redPdCombination,
        infraredPdCombination,
        greenPdCombination,
        redLedCombination,
        infraredLedCombination,
        greenLedCombination);
  }

  /// Query the MEMS sensor configuration
  Future<PluginResponse?> appQueryMems() {
    return YcProductPluginPlatform.instance.appQueryMems();
  }

  /// Turn MEMS sensors on or off (type: rawValue of YCMEMSSensorType, the MEMS sensor type)
  // case accelerometer3Axis = 1  //  BIT0: 3-axis accelerometer
  // case gyroscope3Axis     = 2  //  BIT1: 3-axis gyroscope
  // case magnetometer3Axis  = 4  //  BIT2: 3-axis magnetometer
  Future<PluginResponse?> appMemsSwitch(List<int> type, bool isEnable) {
    return YcProductPluginPlatform.instance.appMemsSwitch(isEnable, type);
  }
}

/// Query the collected history
extension CollectData on YcProductPlugin {
  /// Query the basic information
  Future<PluginResponse?> queryCollectDataBasicInfo(
      DeviceCollectDataType type) {
    return YcProductPluginPlatform.instance.queryCollectDataBasicInfo(type);
  }

  /// Query the history
  Future<PluginResponse?> queryCollectDataInfo(
      DeviceCollectDataType type, int index) {
    return YcProductPluginPlatform.instance.queryCollectDataInfo(type, index);
  }

  /// Delete the history
  Future<PluginResponse?> deleteCollectData(
      DeviceCollectDataType type, int index) {
    return YcProductPluginPlatform.instance.deleteCollectData(type, index);
  }
}
/// jlvideo
extension JlVideo on YcProductPlugin {
  /// Start speech recognition
  Future<PluginResponse?> startSpeechRecognition(
      ) {
    return YcProductPluginPlatform.instance.startSpeechRecognition();
  }

  // End speech recognition
  Future<PluginResponse?> stopSpeechRecognition(
      ) {
    return YcProductPluginPlatform.instance.stopSpeechRecognition();
  }
}
/// otA
extension DeviceOta on YcProductPlugin {
  Future<void> deviceUpgrade(DeviceMcuPlatform mcuPlatform,
      String firmwareAbsolutePath, OTAProcessCallback processCallBack) {
    return YcProductPluginPlatform.instance
        .deviceUpgrade(mcuPlatform, firmwareAbsolutePath, processCallBack);
  }
}

/// Watch face files
extension WatchFace on YcProductPlugin {
  /// Query the watch faces
  Future<PluginResponse<List<DeviceWatchInfo>>?> queryWatchFaceInfo() {
    return YcProductPluginPlatform.instance.queryWatchFaceInfo();
  }

  /// Switch the watch face
  Future<PluginResponse?> changeWatchFace(int dialID) {
    return YcProductPluginPlatform.instance.changeWatchFace(dialID);
  }

  /// Delete a watch face
  Future<PluginResponse?> deleteWatchFace(int dialID) {
    return YcProductPluginPlatform.instance.deleteWatchFace(dialID);
  }

  /// Download a watch face
  Future<PluginResponse?> installWatchFace(
      bool isEnable,
      int dialID,
      int blockCount,
      int dialVersion,
      String filePath,
      ProcessCallback processCallback) {
    return YcProductPluginPlatform.instance.installWatchFace(
        isEnable, dialID, blockCount, dialVersion, filePath, processCallback);
  }

  /// Get the parameters of a custom watch face
  Future<PluginResponse<DeviceCustomWatchFaceDataInfo>?>
      queryDeviceCustomWatchFaceInfo(String filePath) {
    return YcProductPluginPlatform.instance
        .queryDeviceCustomWatchFaceInfo(filePath);
  }

  /// Download a custom watch face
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
      ProcessCallback processCallback) {
    return YcProductPluginPlatform.instance.installCustomWatchFace(
        dialID,
        filePath,
        backgroundImage,
        thumbnail,
        timeX,
        timeY,
        redColor,
        greenColor,
        blueColor,
        processCallback);
  }

  /// Switch the JieLi watch face
  Future<PluginResponse?> changeJieLiWatchFace(String watchName) {
    return YcProductPluginPlatform.instance.changeJieLiWatchFace(watchName);
  }

  /// Delete a JieLi watch face
  Future<PluginResponse?> deleteJieLiWatchFace(String watchName) {
    return YcProductPluginPlatform.instance.deleteJieLiWatchFace(watchName);
  }

  /// Install a JieLi watch face
  Future<PluginResponse?> installJieLiWatchFace(
      String watchName, String filePath, ProcessCallback processCallback) {
    return YcProductPluginPlatform.instance
        .installJieLiWatchFace(watchName, filePath, processCallback);
  }

  /// Query the device's information
  Future<PluginResponse<DeviceDisplayParametersInfo>?>
      queryDeviceDisplayParametersInfo() {
    return YcProductPluginPlatform.instance.queryDeviceDisplayParametersInfo();
  }

  /// Download a custom JieLi watch face
  /// watchName name of the watch face, such as watch900
  /// backgroundPath absolute path of the background image
  /// backgroundImageWidth/backgroundImageHeight width/height of the background image
  /// thumbnailPath absolute path of the thumbnail
  /// thumbnailWidth/thumbnailHeight size of the thumbnail
  /// DeviceWatchFaceTimePosition - where the time is shown
  /// timeTextColor color of the time text - RGB565
  /// processCallback progress of the installation
  Future<PluginResponse?> installJieLiCustomWatchFace(
      String watchName,
      String backgroundPath,
      String thumbnailPath,
      DeviceWatchFaceTimePosition timePosition,
      int timeTextColor,
      DeviceDisplayParametersInfo info,
      ProcessCallback processCallback) {
    return YcProductPluginPlatform.instance.installJieLiCustomWatchFace(
        watchName,
        backgroundPath,
        thumbnailPath,
        timePosition,
        timeTextColor,
        info,
        processCallback);
  }

  /// Query the JieLi contacts
  Future<PluginResponse<List<DeviceContactInfo>>?> queryJieLiDeviceContacts() {
    return YcProductPluginPlatform.instance.queryJieLiDeviceContacts();
  }

  /// Update the JieLi contacts
  Future<PluginResponse?> updateJieLiDeviceContacts(
      List<DeviceContactInfo> items) {
    return YcProductPluginPlatform.instance.updateJieLiDeviceContacts(items);
  }

  /// Update the contact list
  Future<PluginResponse?> updateDeviceContacts(List<DeviceContactInfo> items) {
    return YcProductPluginPlatform.instance.updateDeviceContacts(items);
  }

  /// Get the log files
  Future<PluginResponse?> getLogFilePath(LoggerType logType) {
    return YcProductPluginPlatform.instance.getLogFilePath(logType);
  }

  /// Clear the SDK logs
  Future<PluginResponse?> clearSDKLog() {
    return YcProductPluginPlatform.instance.clearSDKLog();
  }

  Future<PluginResponse?> shareLogFile() {
    return YcProductPluginPlatform.instance.shareLogFile();
  }

  /// Query the alarms
  Future<PluginResponse?> settingGetAllAlarm() {
    return YcProductPluginPlatform.instance.settingGetAllAlarm();
  }

  /// Add an alarm
  Future<PluginResponse?> settingAddAlarm(
      int type, int startHour, int startMin, String weekRepeat, int delayTime) {
    return YcProductPluginPlatform.instance
        .settingAddAlarm(type, startHour, startMin, weekRepeat, delayTime);
  }

  /// Change an alarm
  Future<PluginResponse?> settingModfiyAlarm(
      int startHour,
      int startMin,
      int newType,
      int newStartHour,
      int newStartMin,
      String newWeekRepeat,
      int newDelayTime) {
    return YcProductPluginPlatform.instance.settingModfiyAlarm(
        startHour,
        startMin,
        newType,
        newStartHour,
        newStartMin,
        newWeekRepeat,
        newDelayTime);
  }

  /// Incoming call reminder
  Future<PluginResponse?> updateCallAlerts(bool isAlerts) {
    return YcProductPluginPlatform.instance.updateCallAlerts(isAlerts);
  }

  Future<PluginResponse?> shutdown() {
    return YcProductPluginPlatform.instance.shutdown();
  }

  Future<PluginResponse?> startListening() {
    return YcProductPluginPlatform.instance.startListening();
  }

  Future<PluginResponse?> settingVibrationIntensity(int level) {
    return YcProductPluginPlatform.instance.settingVibrationIntensity(level);
  }
}
