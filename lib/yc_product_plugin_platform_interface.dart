import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'yc_product_plugin_method_channel.dart';
import 'yc_product_plugin_data_type.dart';

abstract class YcProductPluginPlatform extends PlatformInterface {
  /// Constructs a YcProductPluginPlatform.
  YcProductPluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static YcProductPluginPlatform _instance = MethodChannelYcProductPlugin();

  /// The default instance of [YcProductPluginPlatform] to use.
  ///
  /// Defaults to [MethodChannelYcProductPlugin].
  static YcProductPluginPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [YcProductPluginPlatform] when
  /// they register themselves.
  static set instance(YcProductPluginPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<void> initPlugin(
      {bool isReconnectEnable = true, bool isLogEnable = false}) {
    throw UnimplementedError(
        'initPlugin({bool isReconnectEnable = true, bool isLogEnable = false}) has not been implemented.');
  }

  Future<void> clearQueue() {
    throw UnimplementedError('clearQueue has not been implemented.');
  }

  Future<void> resetBond() {
    throw UnimplementedError('resetBond has not been implemented.');
  }

  Future<void> exitScanDevice() {
    throw UnimplementedError('exitScanDevice has not been implemented.');
  }

  Future<List<BluetoothDevice>?> scanDevice({int time = 6}) {
    throw UnimplementedError('scanDevice has not been implemented.');
  }

  Future<void> stopScanDevice() {
    throw UnimplementedError('stopScanDevice has not been implemented.');
  }

  Future<void> setReconnectEnabled(bool isReconnectEnable) {
    throw UnimplementedError('setReconnectEnabled has not been implemented.');
  }

  /// Start listening
  void onListening(void Function(dynamic event) onData) {
    throw UnimplementedError('onListening has not been implemented.');
  }

  /// Stop listening
  void cancelListening() {
    throw UnimplementedError('cancelListening has not been implemented.');
  }

  // Connect a device
  Future<bool?> connectDevice(String deviceIdentifier) {
    throw UnimplementedError('connectDevice has not been implemented.');
  }

  /// Reconnects to a saved ring without a scan.
  Future<bool> reconnectDevice({String? deviceIdentifier, String? macAddress}) {
    throw UnimplementedError('reconnectDevice has not been implemented.');
  }

  // Disconnected
  Future<bool?> disconnectDevice({String deviceIdentifier = ""}) {
    throw UnimplementedError('disconnectDevice has not been implemented.');
  }

  Future<int?> getBluetoothState() {
    throw UnimplementedError('getBluetoothState has not been implemented.');
  }

  /// Get the device's feature list
  Future<DeviceFeature?> getDeviceFeature() {
    throw UnimplementedError('getDeviceFeature has not been implemented.');
  }

  /// Sync the health history
  /// healthDataType - a HealthDataType value
  /// Returns a Map {"code": PluginState, "datas": json }
  Future<PluginResponse<List>?> queryDeviceHealthData(int healthDataType) {
    throw UnimplementedError('queryDeviceHealthData has not been implemented.');
  }

  /// Delete the health history
  /// healthDataType - a HealthDataType value
  Future<PluginResponse?> deleteDeviceHealthData(int healthDataType) {
    throw UnimplementedError(
        'deleteDeviceHealthData has not been implemented.');
  }

  /// Query the device's basic information
  Future<PluginResponse<DeviceBasicInfo>?> queryDeviceBasicInfo() {
    throw UnimplementedError('queryDeviceBasicInfo has not been implemented.');
  }

  /// Query the device's MAC address
  Future<PluginResponse<String>?> queryDeviceMacAddress() {
    throw UnimplementedError('queryDeviceMacAddress has not been implemented.');
  }

  /// Query the device model
  Future<PluginResponse<String>?> queryDeviceModel() {
    throw UnimplementedError('queryDeviceModel has not been implemented.');
  }

  /// Query the device's platform
  Future<PluginResponse<DeviceMcuPlatform>?> queryDeviceMCU() {
    throw UnimplementedError('queryDeviceMCU has not been implemented.');
  }

  /// Set the time
  Future<PluginResponse?> setDeviceSyncPhoneTime() {
    throw UnimplementedError(
        'setDeviceSyncPhoneTime has not been implemented.');
  }

  /// Set the step goal
  Future<PluginResponse?> setDeviceStepGoal(int step) {
    throw UnimplementedError('setDeviceStepGoal has not been implemented.');
  }

  /// Set the sleep goal
  Future<PluginResponse?> setDeviceSleepGoal(int hour, int minute) {
    throw UnimplementedError('setDeviceSleepGoal has not been implemented.');
  }

  /// Set the user information
  Future<PluginResponse?> setDeviceUserInfo(
      int height, int weight, int age, DeviceUserGender gender) {
    throw UnimplementedError('setDeviceUserInfo has not been implemented.');
  }

  /// Skin color setting
  Future<PluginResponse?> setDeviceSkinColor(
      {DeviceSkinColorLevel level = DeviceSkinColorLevel.yellow}) {
    throw UnimplementedError('setDeviceSkinColor has not been implemented.');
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
    throw UnimplementedError('setDeviceUnit has not been implemented.');
  }

  /// Anti-loss setting
  Future<PluginResponse?> setDeviceAntiLost(bool isEnable) {
    throw UnimplementedError('setDeviceAntiLost has not been implemented.');
  }

  /// Set do not disturb
  Future<PluginResponse?> setDeviceNotDisturb(bool isEnable, int startHour,
      int startMinute, int endHour, int endMinute) {
    throw UnimplementedError('setDeviceNotDisturb has not been implemented.');
  }

  /// Set the language
  /// language - DeviceLanguageType
  Future<PluginResponse?> setDeviceLanguage(int language) {
    throw UnimplementedError('setDeviceLanguage has not been implemented.');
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
    throw UnimplementedError('setDeviceSedentary has not been implemented.');
  }

  Future<PluginResponse?> setDevicePeriodicReminderTask(
      DevicePeriodicReminderType reminderType,
      bool isEnable,
      int startHour,
      int startMinute,
      int endHour,
      int endMinute,
      int interval,
      Set<int> repeat,
      String content) {
    throw UnimplementedError(
        'setDevicePeriodicReminderTask has not been implemented.');
  }

  /// Left or right hand
  Future<PluginResponse?> setDeviceWearingPosition(
      DeviceWearingPositionType wearingPosition) {
    throw UnimplementedError(
        'setDeviceWearingPosition has not been implemented.');
  }

  /// The phone's system
  Future<PluginResponse?> setPhoneSystemInfo() {
    throw UnimplementedError('setPhoneSystemInfo has not been implemented.');
  }

  /// Raise the wrist to wake the screen
  Future<PluginResponse?> setDeviceWristBrightScreen(bool isEnable) {
    throw UnimplementedError(
        'setDeviceWristBrightScreen has not been implemented.');
  }

  /// Brightness setting
  Future<PluginResponse?> setDeviceDisplayBrightness(
      DeviceDisplayBrightnessLevel level) {
    throw UnimplementedError(
        'DeviceDisplayBrightnessLevel has not been implemented.');
  }

  /// Health monitoring (heart rate monitoring)
  Future<PluginResponse?> setDeviceHealthMonitoringMode(
      {bool isEnable = true, int interval = 60}) {
    throw UnimplementedError(
        'setDeviceHealthMonitoringMode has not been implemented.');
  }

  /// Temperature monitoring
  Future<PluginResponse?> setDeviceTemperatureMonitoringMode(
      {bool isEnable = true, int interval = 60}) {
    throw UnimplementedError(
        'setDeviceTemperatureMonitoringMode has not been implemented.');
  }

  /// Heart rate alarm
  Future<PluginResponse?> setDeviceHeartRateAlarm(
      {bool isEnable = true, int maxHeartRate = 100, int minHeartRate = 30}) {
    throw UnimplementedError(
        'setDeviceHeartRateAlarm has not been implemented.');
  }

  /// Blood pressure alarm
  Future<PluginResponse?> setDeviceBloodPressureAlarm(
      bool isEnable,
      int maximumSystolicBloodPressure,
      int maximumDiastolicBloodPressure,
      int minimumSystolicBloodPressure,
      int minimumDiastolicBloodPressure) {
    throw UnimplementedError(
        'setDeviceBloodPressureAlarm has not been implemented.');
  }

  /// Blood oxygen alarm
  Future<PluginResponse?> setDeviceBloodOxygenAlarm(
      {bool isEnable = true, int minimum = 90}) {
    throw UnimplementedError(
        'setDeviceBloodOxygenAlarm has not been implemented.');
  }

  /// Respiratory rate alarm
  Future<PluginResponse?> setDeviceRespirationRateAlarm(
      bool isEnable, int maximum, int minimum) {
    throw UnimplementedError(
        'setDeviceRespirationRateAlarm has not been implemented.');
  }

  /// Temperature alarm
  Future<PluginResponse?> setDeviceTemperatureAlarm(
      bool isEnable, String maximumTemperature, String minimumTemperature) {
    throw UnimplementedError(
        'setDeviceTemperatureAlarm has not been implemented.');
  }

  /// Get the theme
  Future<PluginResponse<DeviceThemeInfo>?> queryDeviceTheme() {
    throw UnimplementedError('queryDeviceTheme has not been implemented.');
  }

  /// Set the theme
  Future<PluginResponse?> setDeviceTheme(int index) {
    throw UnimplementedError('setDeviceTheme has not been implemented.');
  }

  /// Set the time of the sleep reminder
  Future<PluginResponse?> setDeviceSleepReminder(
      bool isEnable, int hour, int minute, Set<int> repeat) {
    throw UnimplementedError(
        'setDeviceSleepReminder has not been implemented.');
  }

  /// Notification switch (ANCS)
  /// items - DeviceInfoPushType members
  Future<PluginResponse?> setDeviceInfoPush(
      bool isEnable, Set<DeviceInfoPushType> items) {
    throw UnimplementedError('setDeviceInfoPush has not been implemented.');
  }

  /// Restore the factory settings
  Future<PluginResponse?> restoreFactorySettings() {
    throw UnimplementedError(
        'restoreFactorySettings has not been implemented.');
  }

  /// Menstrual cycle
  /// time - start time, in seconds
  /// duration - length of the period, in days
  /// cycle - length of the cycle
  Future<PluginResponse?> sendDeviceMenstrualCycle(
      int time, int duration, int cycle) {
    throw UnimplementedError(
        'sendDeviceMenstrualCycle has not been implemented.');
  }

  /// Send the phone's unique UUID
  Future<PluginResponse?> sendPhoneUUIDToDevice(String content) {
    throw UnimplementedError('sendPhoneUUIDToDevice has not been implemented.');
  }

  /// Find the device
  Future<PluginResponse?> findDevice(
      {int remindCount = 5, int remindInterval = 1}) {
    throw UnimplementedError('findDevice has not been implemented.');
  }

  /// Shut down, reset, restart
  Future<PluginResponse?> deviceSystemOperator(DeviceSystemOperator operator) {
    throw UnimplementedError('deviceSystemOperator has not been implemented.');
  }

  /// Blood pressure calibration
  Future<PluginResponse?> bloodPressureCalibration(
      int systolicBloodPressure, int diastolicBloodPressure) {
    throw UnimplementedError(
        'bloodPressureCalibration has not been implemented.');
  }

  /// Temperature calibration
  Future<PluginResponse?> temperatureCalibration() {
    throw UnimplementedError(
        'temperatureCalibration has not been implemented.');
  }

  /// Blood glucose calibration
  Future<PluginResponse?> bloodGlucoseCalibration(
      DeviceBloodGlucoseCalibrationaMode mode, String value) {
    throw UnimplementedError(
        'bloodGlucoseCalibration has not been implemented.');
  }

  /// Send the weather
  Future<PluginResponse?> sendTodayWeather(DeviceWeatherType weatherType,
      int lowestTemperature, int highestTemperature, int realTimeTemperature) {
    throw UnimplementedError('sendTodayWeather has not been implemented.');
  }

  /// Send tomorrow's weather
  Future<PluginResponse?> sendTomorrowWeather(DeviceWeatherType weatherType,
      int lowestTemperature, int highestTemperature, int realTimeTemperature) {
    throw UnimplementedError('sendTomorrowWeather has not been implemented.');
  }

  /// Waveform upload control
  Future<PluginResponse?> waveDataUpload(
      YCWaveUploadState state, YCWaveDataType dataType) {
    throw UnimplementedError('sendTomorrowWeather has not been implemented.');
  }

  /// Uric acid calibration
  /// uricAcid - umol/L
  Future<PluginResponse?> uricAcidCalibration(int uricAcid) {
    throw UnimplementedError('uricAcidCalibration has not been implemented.');
  }

  /// Blood lipid calibration
  /// cholesterol - in mmol/L
  Future<PluginResponse?> bloodFatCalibration(String cholesterol) {
    throw UnimplementedError('bloodFatCalibration has not been implemented.');
  }

  /// Message push
  Future<PluginResponse?> appPushNotifications(
      AndroidDevicePushNotificationType type, String title, String contents) {
    throw UnimplementedError('appPushNotifications has not been implemented.');
  }

  /// Send a business card
  Future<PluginResponse?> sendBusinessCard(int type, String contents) {
    throw UnimplementedError('sendBusinessCard has not been implemented.');
  }

  /// Query a business card
  Future<PluginResponse?> queryBusinessCard(int type) {
    throw UnimplementedError('queryBusinessCard has not been implemented.');
  }

  ///  The device leaves sleep
  Future<PluginResponse?> sendDeviceQuiteSleep() {
    throw UnimplementedError('sendDeviceQuiteSleep has not been implemented.');
  }

  ///  Set the real-time sample rate
  Future<PluginResponse?> appConfigureSampleRate(int type, int sampleRate) {
    throw UnimplementedError(
        'configRealTimeSamplingRate has not been implemented.');
  }

  /// Set the real-time PPG parameters
  Future<PluginResponse?> appConfigureRealTimePpg(
      List<int> ledCombList,
      int proximityLedRaw,
      List<int> redPdList,
      List<int> infraredPdList,
      List<int> greenPdList,
      List<int> redLedList,
      List<int> infraredLedList,
      List<int> greenLedList) {
    throw UnimplementedError(
        'configRealTimePPGParam has not been implemented.');
  }

  /// Query the MEMS sensor configuration
  Future<PluginResponse?> appQueryMems() {
    throw UnimplementedError('queryMemsSensorConfig has not been implemented.');
  }

  ///  Turn MEMS sensors on or off
  Future<PluginResponse?> appMemsSwitch(bool isEnable, List<int> type) {
    throw UnimplementedError('appControlMems has not been implemented.');
  }

  /// Make the device enter or leave photo mode
  Future<PluginResponse?> appControlTakePhoto(bool isEnable) {
    throw UnimplementedError('appControlTakePhoto has not been implemented.');
  }

  /// Control a sport
  Future<PluginResponse?> appControlSport(
      DeviceSportState state, int sportType) {
    throw UnimplementedError('appControlSport has not been implemented.');
  }

  /// Measurement type
  Future<PluginResponse?> appControlMeasureHealthData(
      bool isEnable, DeviceAppControlMeasureHealthDataType healthDataType) {
    throw UnimplementedError(
        'appControlMeasureHealthData has not been implemented.');
  }

  /// Control the upload of real-time data
  Future<PluginResponse?> realTimeDataUpload(
      bool isEnable, DeviceRealTimeDataType dataType) {
    throw UnimplementedError('realTimeDataUpload has not been implemented.');
  }

  /// Start an ECG measurement
  Future<PluginResponse?> startECGMeasurement() {
    throw UnimplementedError('startECGMeasurement has not been implemented.');
  }

  /// End the ECG measurement
  Future<PluginResponse?> stopECGMeasurement() {
    throw UnimplementedError('stopECGMeasurement has not been implemented.');
  }

  /// Get the ECG result
  Future<PluginResponse<DeviceECGResult>?> getECGResult() {
    throw UnimplementedError('getECGResult has not been implemented.');
  }

  /// Query the basic information
  Future<PluginResponse?> queryCollectDataBasicInfo(
      DeviceCollectDataType type) {
    throw UnimplementedError(
        'queryCollectDataBasicInfo has not been implemented.');
  }

  /// Query the history
  Future<PluginResponse?> queryCollectDataInfo(
      DeviceCollectDataType type, int index) {
    throw UnimplementedError('queryCollectDataInfo has not been implemented.');
  }

  /// Delete the history
  Future<PluginResponse?> deleteCollectData(
      DeviceCollectDataType type, int index) {
    throw UnimplementedError('deleteCollectData has not been implemented.');
  }

  /// Start speech recognition
  Future<PluginResponse?> startSpeechRecognition() {
    throw UnimplementedError(
        'startSpeechRecognition has not been implemented.');
  }

  /// End speech recognition
  Future<PluginResponse?> stopSpeechRecognition() {
    throw UnimplementedError('stopSpeechRecognition has not been implemented.');
  }

  /// OTA upgrade
  Future<void> deviceUpgrade(DeviceMcuPlatform mcuPlatform,
      String firmwareAbsolutePath, OTAProcessCallback processCallBack) {
    throw UnimplementedError('deviceUpgrade has not been implemented.');
  }

  /// Query the watch faces
  Future<PluginResponse<List<DeviceWatchInfo>>?> queryWatchFaceInfo() {
    throw UnimplementedError('queryWatchFaceInfo has not been implemented.');
  }

  /// Switch the watch face
  Future<PluginResponse?> changeWatchFace(int dialID) {
    throw UnimplementedError('changeWatchFace has not been implemented.');
  }

  /// Delete a watch face
  Future<PluginResponse?> deleteWatchFace(int dialID) {
    throw UnimplementedError('deleteWatchFace has not been implemented.');
  }

  /// Download a watch face
  Future<PluginResponse?> installWatchFace(
      bool isEnable,
      int dialID,
      int blockCount,
      int dialVersion,
      String filePath,
      ProcessCallback processCallback) {
    throw UnimplementedError('installWatchFace has not been implemented.');
  }

  /// Get the parameters of a custom watch face
  Future<PluginResponse<DeviceCustomWatchFaceDataInfo>?>
      queryDeviceCustomWatchFaceInfo(String filePath) {
    throw UnimplementedError(
        'queryDeviceCustomWatchFaceInfo has not been implemented.');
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
    throw UnimplementedError(
        'installCustomWatchFace has not been implemented.');
  }

  /// Switch the JieLi watch face
  Future<PluginResponse?> changeJieLiWatchFace(String watchName) {
    throw UnimplementedError('changeJieLiWatchFace has not been implemented.');
  }

  /// Delete a JieLi watch face
  Future<PluginResponse?> deleteJieLiWatchFace(String watchName) {
    throw UnimplementedError('deleteJieLiWatchFace has not been implemented.');
  }

  /// Download a watch face
  Future<PluginResponse?> installJieLiWatchFace(
      String watchName, String filePath, ProcessCallback processCallback) {
    throw UnimplementedError('installJieLiWatchFace has not been implemented.');
  }

  /// Query the device's information
  Future<PluginResponse<DeviceDisplayParametersInfo>?>
      queryDeviceDisplayParametersInfo() {
    throw UnimplementedError(
        'queryDeviceDisplayParametersInfo has not been implemented.');
  }

  /// Download a custom JieLi watch face
  Future<PluginResponse?> installJieLiCustomWatchFace(
      String watchName,
      String backgroundPath,
      String thumbnailPath,
      DeviceWatchFaceTimePosition timePosition,
      int timeTextColor,
      DeviceDisplayParametersInfo info,
      ProcessCallback processCallback) {
    throw UnimplementedError(
        'installJieLiCustomWatchFace has not been implemented.');
  }

  /// Query the JieLi contacts
  Future<PluginResponse<List<DeviceContactInfo>>?> queryJieLiDeviceContacts() {
    throw UnimplementedError(
        'queryJieLiDeviceContacts has not been implemented.');
  }

  /// Update the JieLi contacts
  Future<PluginResponse?> updateJieLiDeviceContacts(
      List<DeviceContactInfo> items) {
    throw UnimplementedError(
        'updateJieLiDeviceContacts has not been implemented.');
  }

  /// Update the contacts
  Future<PluginResponse?> updateDeviceContacts(List<DeviceContactInfo> items) {
    throw UnimplementedError('updateDeviceContacts has not been implemented.');
  }

  /// Get the log files
  Future<PluginResponse?> getLogFilePath(LoggerType logType) {
    throw UnimplementedError('getLogFilePath has not been implemented.');
  }

  /// Clear the log files
  Future<PluginResponse?> clearSDKLog() {
    throw UnimplementedError('getLogFilePath has not been implemented.');
  }

  Future<PluginResponse?> shareLogFile() {
    throw UnimplementedError('shareLogFile has not been implemented.');
  }

  Future<PluginResponse?> settingGetAllAlarm() {
    throw UnimplementedError('getLogFilePath has not been implemented.');
  }

  Future<PluginResponse?> settingAddAlarm(
      int type, int startHour, int startMin, String weekRepeat, int delayTime) {
    throw UnimplementedError('getLogFilePath has not been implemented.');
  }

  Future<PluginResponse?> settingModfiyAlarm(
      int startHour,
      int startMin,
      int newType,
      int newStartHour,
      int newStartMin,
      String newWeekRepeat,
      int newDelayTime) {
    throw UnimplementedError('getLogFilePath has not been implemented.');
  }

  Future<PluginResponse?> updateCallAlerts(bool isAlerts) {
    throw UnimplementedError('isAlerts has not been implemented.');
  }

  Future<PluginResponse?> shutdown() {
    throw UnimplementedError('isAlerts has not been implemented.');
  }

  Future<PluginResponse?> startListening() {
    throw UnimplementedError('isAlerts has not been implemented.');
  }

  Future<PluginResponse?> settingVibrationIntensity(int level) {
    throw UnimplementedError(
        'settingVibrationIntensity has not been implemented.');
  }
}
