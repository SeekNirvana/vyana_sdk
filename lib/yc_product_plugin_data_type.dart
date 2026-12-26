// Classes that the plugin needs

import 'dart:core';

/// OTA callback
/// code -  a DeviceUpdateState status code
/// process - progress, 0.0 ~ 1.0
/// errorString - error information
typedef OTAProcessCallback = void Function(
    int code, double process, String? errorString);

/// Ordinary progress
typedef ProcessCallback = OTAProcessCallback;

/// Upgrade state
class DeviceUpdateState {
  static const int start = 0; // Start
  static const int upgradingResources = 1; // Upgrading the resources
  static const int upgradeResourcesFinished = 2; // Finished upgrading the resources
  static const int upgradingFirmware = 3; // Upgrading the firmware
  static const int succeed = 4;
  static const int failed = 5;

  static const int installingWatchFace = 6; // Installing the watch face
}

/// Result of a plugin call
class PluginResponse<T> {
  /// Status of the result, a PluginState
  final int statusCode;

  /// List of results
  final T data;

  /// Constructor
  PluginResponse(this.statusCode, this.data);
}

/// Status of the plugin's API
class PluginState {
  static const int succeed = 0; // Succeeded
  static const int failed = 1; // Failed
  static const int unavailable = 2; // Not supported by the device
}

/// Types of event sent by the native side
class NativeEventType {
  /// Connected device's information
  static const String deviceInfo = "deviceInfo";

  /// Bluetooth state changed
  static const String bluetoothStateChange = "bluetoothStateChange";

  /// The device's photo state changed
  static const String deviceControlPhotoStateChange =
      "deviceControlPhotoStateChange";

  /// The device's find-phone state changed
  static const String deviceControlFindPhoneStateChange =
      "deviceControlFindPhoneStateChange";

  /// The device's one-tap measurement state changed
  static const String deviceHealthDataMeasureStateChange =
      "deviceHealthDataMeasureStateChange";

  /// The device's sport state changed
  static const String deviceSportStateChange = "deviceSportStateChange";

  /// The device's watch face was switched
  static const String deviceWatchFaceChange = "deviceWatchFaceChange";

  /// JieLi watch face was switched
  static const String deviceJieLiWatchFaceChange = "deviceJieLiWatchFaceChange";

  // MARK: - Real-time data

  /// Steps
  static const String deviceRealStep = "deviceRealStep";

  /// Sport
  static const String deviceRealSport = "deviceRealSport";

  /// Heart rate
  static const String deviceRealHeartRate = "deviceRealHeartRate";

  /// Blood pressure
  static const String deviceRealBloodPressure = "deviceRealBloodPressure";

  /// Blood oxygen
  static const String deviceRealBloodOxygen = "deviceRealBloodOxygen";

  /// Temperature
  static const String deviceRealTemperature = "deviceRealTemperature";

  /// Stress
  static const String deviceRealPressure = "deviceRealPressure";

  /// Maximal oxygen uptake (VO2 max)
  static const String deviceRealVo2max = "deviceRealVo2max";

  /// Blood glucose
  static const String deviceRealBloodGlucose = "deviceRealBloodGlucose";

  /// HRV
  static const String deviceRealHRV = "deviceRealHRV";

  /// Real-time ECG data
  static const String deviceRealECGData = "deviceRealECGData";

  /// Real-time ACC data
  static const String deviceRealACCData = "deviceRealACCData";

  /// Real-time ECG data, filtered
  static const String deviceRealECGFilteredData = "deviceRealECGFilteredData";

  /// Real-time PPG data
  static const String deviceRealPPGData = "deviceRealPPGData";

  /// Multi-channel PPG data
  static const String deviceMultiChannelPPGData = "deviceMultiChannelPPGData";

  /// Real-time RR data
  static const String deviceRealECGAlgorithmRR = "deviceRealECGAlgorithmRR";

  /// Real-time HRV data
  static const String deviceRealECGAlgorithmHRV = "deviceRealECGAlgorithmHRV";

  static final String deviceEndECG = "deviceEndECG";

  static final String appECGPPGStatus = "appECGPPGStatus";

  /// JieLi speech recognition state
  static final String deviceJLAudioState = "deviceJLAudioState";

  /// JieLi speech recognition finished
  static final String deviceJLAudioComplete = "deviceJLAudioComplete";
}

// ============     Bluetooth ================

/// Bluetooth state
class BluetoothState {
  static const int off = 0; // Bluetooth off
  static const int on = 1; // Bluetooth on
  static const int connected = 2; // Connected
  static const int connectFailed = 3; // Connection failed
  static const int disconnected = 4; // Disconnected
}

/// Bluetooth properties
class BluetoothDevice {
  /// MAC address (may be unavailable on iOS)
  String macAddress = "";

  /// The device's identifier (on iOS; the same as macAddress on Android; used to connect)
  String deviceIdentifier = "";

  /// Device name
  String name = "";

  /// Signal strength
  int rssiValue = 0;

  /// The device's firmware version
  int firmwareVersion = 0;

  /// The device's ring size
  int deviceSize = 0;

  /// The device's color
  int deviceColor = 0;

  /// Image index
  int imageIndex = 0;

  // Create a Bluetooth device
  BluetoothDevice.formJson(Map json) {
    macAddress = json["macAddress"];
    deviceIdentifier = json["deviceIdentifier"];
    name = json["name"];
    rssiValue = json["rssiValue"];
    if (json.containsKey("firmwareVersion")) {
      firmwareVersion = json["firmwareVersion"];
    }
    if (json.containsKey("deviceSize")) {
      deviceSize = json["deviceSize"];
    }
    if (json.containsKey("deviceColor")) {
      deviceColor = json["deviceColor"];
    }
    if (json.containsKey("imageIndex")) {
      imageIndex = json["imageIndex"];
    }
  }

  /// Feature list
  DeviceFeature? deviceFeature;

  /// Device platform
  DeviceMcuPlatform? mcuPlatform;

  /// Device model
  String? deviceModel;
}

/// Chip model
enum DeviceMcuPlatform { nrf52832, rtk8762c, rtk8762d, jl701n, jl632n }

/// Feature list
class DeviceFeature {
  /// Blood pressure
  bool isSupportBloodPressure = false;

  /// Language setting
  bool isSupportLanguageSettings = false;

  /// Message push (master switch)
  bool isSupportInformationPush = false;

  /// Heart rate
  bool isSupportHeartRate = false;

  /// OTA upgrade
  bool isSupportOta = true;

  /// Real-time data upload
  bool isSupportRealTimeDataUpload = false;

  /// Sleep
  bool isSupportSleep = false;

  /// Steps
  bool isSupportStep = false;

  // MARK: - === Main features 2 ===

  /// Multiple sports
  bool isSupportSport = false;

  /// HRV
  bool isSupportHRV = false;

  /// Respiratory rate
  bool isSupportRespirationRate = false;

  /// Blood oxygen
  bool isSupportBloodOxygen = false;

  /// ECG history
  bool isSupportHistoricalECG = false;

  /// Real-time ECG
  bool isSupportRealTimeECG = false;

  /// Blood pressure alert
  bool isSupportBloodPressureAlarm = false;

  /// Heart rate alert
  bool isSupportHeartRateAlarm = false;

  // MARK: - === Alarm types ====

  /// Number of alarms (alarmClockCount 0 means alarms are not supported)
  bool isSupportAlarm = false;

  /// Alarm type: wake up
  bool isSupportAlarmTypeWakeUp = false;

  /// Alarm type: wake up
  bool isSupportAlarmTypeSleep = false;

  /// Alarm type: exercise
  bool isSupportAlarmTypeExercise = false;

  /// Alarm type: take medicine
  bool isSupportAlarmTypeMedicine = false;

  /// Alarm type: appointment
  bool isSupportAlarmTypeAppointment = false;

  /// Alarm type: party
  bool isSupportAlarmTypeParty = false;

  /// Alarm type: meeting
  bool isSupportAlarmTypeMeeting = false;

  /// Alarm type: custom
  bool isSupportAlarmTypeCustom = false;

  // MARK: - === Message push ===

  // Group 1
  bool isSupportInformationTypeTwitter = false;
  bool isSupportInformationTypeFacebook = false;
  bool isSupportInformationTypeWeiBo = false;
  bool isSupportInformationTypeQQ = false;
  bool isSupportInformationTypeWeChat = false;
  bool isSupportInformationTypeEmail = false;
  bool isSupportInformationTypeSMS = false;
  bool isSupportInformationTypeCall = false;

  // Group 2
  bool isSupportInformationTypeTelegram = false;
  bool isSupportInformationTypeSkype = false;
  bool isSupportInformationTypeSnapchat = false;
  bool isSupportInformationTypeLine = false;
  bool isSupportInformationTypeLinkedIn = false;
  bool isSupportInformationTypeInstagram = false;
  bool isSupportInformationTypeMessenger = false;
  bool isSupportInformationTypeWhatsApp = false;

  // MARK: - === Other features 1 ===

  /// Turn the wrist to wake the screen
  bool isSupportWristBrightScreen = false;

  /// Do not disturb
  bool isSupportDoNotDisturbMode = false;

  /// Blood pressure level setting
  bool isSupportBloodPressureLevelSetting = false;

  /// Factory settings
  bool isSupportFactorySettings = false;

  /// Find the device
  bool isSupportFindDevice = false;

  /// Find the phone
  bool isSupportFindPhone = false;

  /// Anti-loss reminder
  bool isSupportAntiLostReminder = false;

  /// Sedentary reminder
  bool isSupportSedentaryReminder = false;

  // MARK: - === Other features 2 ===

  /// Encrypted data upload
  bool isSupportUploadDataEncryption = false;

  /// Calls
  bool isSupportCall = false;

  /// ECG diagnosis
  bool isSupportECGDiagnosis = false;

  /// Tomorrow's weather
  bool isSupportTomorrowWeather = false;

  /// Today's weather
  bool isSupportTodayWeather = false;

  /// Search nearby
  bool isSupportSearchAround = false;

  /// WeChat Sport
  bool isSupportWeChatSports = false;

  /// Skin color setting
  bool isSupportSkinColorSettings = false;

  // MARK: - === Other features 3 ===

  /// Temperature
  bool isSupportTemperature = false;

  /// Stress
  bool isSupportPressure = false;

  /// Maximal oxygen uptake (VO2 max)
  bool isSupportVo2max = false;

  /// Music control
  bool isSupportMusicControl = false;

  /// Theme
  bool isSupportTheme = false;

  /// Electrode position
  bool isSupportElectrodePosition = false;

  /// Blood pressure calibration
  bool isSupportBloodPressureCalibration = false;

  /// CVRR
  bool isSupportCVRR = false;

  /// Armpit temperature measurement
  bool isSupportAxillaryTemperatureMeasurement = false;

  /// Temperature warning
  bool isSupportTemperatureAlarm = false;

  // MARK: - === Other features 4 ===

  /// Temperature calibration
  bool isSupportTemperatureCalibration = false;

  /// Edit the owner's information
  bool isSupportHostInfomationEdit = false;

  /// Take a photo by hand
  bool isSupportManualPhotographing = false;

  /// Shake to take a photo
  bool isSupportShakePhotographing = false;

  /// Menstrual cycle
  bool isSupportFemalePhysiologicalCycle = false;

  /// Watch faces
  bool isSupportWatchFace = false;

  /// Contacts
  bool isSupportAddressBook = false;

  /// Precise ECG result
  bool isECGResultsAccurate = true;

  // MARK: - Sport modes

  /// Mountain climbing
  bool isSupportMountaineering = false;

  /// Football
  bool isSupportFootball = false;

  /// Table tennis
  bool isSupportPingPang = false;

  /// Outdoor running
  bool isSupportOutdoorRunning = false;

  /// Indoor running
  bool isSupportIndoorRunning = false;

  /// Outdoor walking
  bool isSupportOutdoorWalking = false;

  /// Indoor walking
  bool isSupportIndoorWalking = false;

  /// Real-time monitoring mode
  bool isSupportRealTimeMonitoring = false;

  /// Badminton
  bool isSupportBadminton = false;

  /// Brisk walking
  bool isSupportWalk = false;

  /// Swimming
  bool isSupportSwimming = false;

  /// Basketball
  bool isSupportPlayBall = false;

  /// Rope skipping
  bool isSupportRopeSkipping = false;

  /// Cycling
  bool isSupportRiding = false;

  /// Fitness
  bool isSupportFitness = false;

  /// Running
  bool isSupportRun = false;

  /// Indoor cycling
  bool isSupportIndoorRiding = false;

  /// Stepper
  bool isSupportStepper = false;

  /// Rowing machine
  bool isSupportRowingMachine = false;

  /// Sit-ups
  bool isSupportSitUps = false;

  /// Jumping
  bool isSupportJumping = false;

  /// Weight training
  bool isSupportWeightTraining = false;

  /// Yoga
  bool isSupportYoga = false;

  /// Hiking
  bool isSupportOnFoot = false;

  // MARK: - === Additional features

  /// Sync real-time sport data
  bool isSupportSyncRealSportData = false;

  /// Start a heart rate measurement
  bool isSupportStartHeartRateMeasurement = false;

  /// Start a blood pressure measurement
  bool isSupportStartBloodPressureMeasurement = false;

  /// Start a blood oxygen measurement
  bool isSupportStartBloodOxygenMeasurement = false;

  /// Start a body temperature measurement
  bool isSupportStartBodyTemperatureMeasurement = false;

  /// Start a stress measurement
  bool isSupportStartPressureMeasurement = false;

  /// Start a respiratory rate measurement
  bool isSupportStartRespirationRateMeasurement = false;

  /// Start a blood glucose measurement
  bool isSupportStartBloodGlucoseMeasurement = false;

  /// Start an HRV measurement
  bool isSupportStartHRVMeasurement = false;

  /// Custom watch face
  bool isSupportCustomWatchface = false;

  // =================================================================

  /// Precise blood pressure measurement
  bool isSupportAccurateBloodPressureMeasurement = false;

  /// SOS switch
  bool isSupportSOS = false;

  /// Blood oxygen alarm
  bool isSupportBloodOxygenAlarm = false;

  /// Upload precise blood pressure data in real time
  bool isSupportAccurateBloodPressureRealTimeDataUpload = false;

  /// Viber message push
  bool isSupportInformationTypeViber = false;

  /// Other message push
  bool isSupportInformationTypeOther = false;

  /// Swap the colors of a custom watch face
  bool isFlipCustomDialColor = false;

  /// Five levels of watch brightness
  bool isSupportFiveSpeedBrightness = false;

  // =================================================================

  /// Vibration strength setting
  bool isSupportVibrationIntensitySetting = false;

  /// Screen-on time setting
  bool isSupportScreenTimeSetting = false;

  /// Screen brightness setting
  bool isSupportScreenBrightnessAdjust = true;

  /// Blood glucose measurement
  bool isSupportBloodGlucose = false;

  /// Pause a sport
  bool isSupportSportPause = false;

  /// Whether a delay is supported when a sport disconnects
  bool isSupportMotionDelayDisconnect = false;

  /// Reminder to drink water
  bool isSupportDrinkWaterReminder = false;

  /// Send a business card
  bool isSupportBusinessCard = false;

  /// Uric acid measurement
  bool isSupportUricAcid = false;

  // MARK: - Sport modes 4

  /// Tennis
  bool isSupportVolleyball = false;

  /// Kayaking
  bool isSupportKayak = false;

  /// Roller skating
  bool isSupportRollerSkating = false;

  /// Tennis
  bool isSupportTennis = false;

  /// Golf
  bool isSupportGolf = false;

  /// Elliptical trainer
  bool isSupportEllipticalMachine = false;

  /// Dancing
  bool isSupportDance = false;

  /// Rock climbing
  bool isSupportRockClimbing = false;

  /// Aerobics
  bool isSupportAerobics = false;

  /// Other sports
  bool isSupportOtherSports = false;

  /// Blood ketone measurement
  bool isSupportBloodKetone = false;

  /// Supports Alipay
  bool isSupportAliPay = false;

  /// Android bonding
  bool isSupportAndroidBind = false;

  /// Respiratory rate alert
  bool isSupportRespirationRateAlarm = false;

  /// Blood lipid measurement
  bool isSupportBloodFat = false;

  /// Separate monitoring times (E200 measurement)
  bool isSupportIndependentMonitoringTime = false;

  /// Upload of local recordings
  bool isSupportLocalRecordingFileUpload = false;

  /// Physiotherapy records
  bool isSupportPhysiotherapyRecords = false;

  /// Whether Zoom message push is supported
  bool isSupportInformationTypeZoom = false;

  /// Whether TikTok message push is supported
  bool isSupportInformationTypeTikTok = false;

  /// Whether KakaoTalk message push is supported
  bool isSupportInformationTypeKaKaoTalk = false;

  // MARK: -

  /// Whether sleep reminders are supported
  bool isSupportSleepReminder = false;

  /// Whether device specification settings are supported
  bool isSupportDeviceSpecificationsSetting = false;

  /// Whether uploading sports recorded on the device is supported
  bool isSupportLocalSportDataUpload = false;

  /// Constructor
  DeviceFeature.fromJson(Map map) {
    /// Blood pressure
    isSupportBloodPressure = map["isSupportBloodPressure"];

    /// Language setting
    isSupportLanguageSettings = map["isSupportLanguageSettings"];

    /// Message push (master switch)
    isSupportInformationPush = map["isSupportInformationPush"];

    /// Heart rate
    isSupportHeartRate = map["isSupportHeartRate"];

    /// OTA upgrade
    isSupportOta = map["isSupportOta"];

    /// Real-time data upload
    isSupportRealTimeDataUpload = map["isSupportRealTimeDataUpload"];

    /// Sleep
    isSupportSleep = map["isSupportSleep"];

    /// Steps
    isSupportStep = map["isSupportStep"];

    // MARK: - === Main features 2 ===

    /// Multiple sports
    isSupportSport = map["isSupportSport"];

    /// HRV
    isSupportHRV = map["isSupportHRV"];

    /// Respiratory rate
    isSupportRespirationRate = map["isSupportRespirationRate"];

    /// Blood oxygen
    isSupportBloodOxygen = map["isSupportBloodOxygen"];

    /// ECG history
    isSupportHistoricalECG = map["isSupportHistoricalECG"];

    /// Real-time ECG
    isSupportRealTimeECG = map["isSupportRealTimeECG"];

    /// Blood pressure alert
    isSupportBloodPressureAlarm = map["isSupportBloodPressureAlarm"];

    /// Heart rate alert
    isSupportHeartRateAlarm = map["isSupportHeartRateAlarm"];

    // MARK: - === Alarm types ====

    /// Number of alarms (alarmClockCount 0 means alarms are not supported)
    isSupportAlarm = map["isSupportAlarm"];

    /// Alarm type: wake up
    isSupportAlarmTypeWakeUp = map["isSupportAlarmTypeWakeUp"];

    /// Alarm type: wake up
    isSupportAlarmTypeSleep = map["isSupportAlarmTypeSleep"];

    /// Alarm type: exercise
    isSupportAlarmTypeExercise = map["isSupportAlarmTypeExercise"];

    /// Alarm type: take medicine
    isSupportAlarmTypeMedicine = map["isSupportAlarmTypeMedicine"];

    /// Alarm type: appointment
    isSupportAlarmTypeAppointment = map["isSupportAlarmTypeAppointment"];

    /// Alarm type: party
    isSupportAlarmTypeParty = map["isSupportAlarmTypeParty"];

    /// Alarm type: meeting
    isSupportAlarmTypeMeeting = map["isSupportAlarmTypeMeeting"];

    /// Alarm type: custom
    isSupportAlarmTypeCustom = map["isSupportAlarmTypeCustom"];

    // MARK: - === Message push ===

    // Group 1
    isSupportInformationTypeTwitter = map["isSupportInformationTypeTwitter"];
    isSupportInformationTypeFacebook = map["isSupportInformationTypeFacebook"];
    isSupportInformationTypeWeiBo = map["isSupportInformationTypeWeiBo"];
    isSupportInformationTypeQQ = map["isSupportInformationTypeQQ"];
    isSupportInformationTypeWeChat = map["isSupportInformationTypeWeChat"];
    isSupportInformationTypeEmail = map["isSupportInformationTypeEmail"];
    isSupportInformationTypeSMS = map["isSupportInformationTypeSMS"];
    isSupportInformationTypeCall = map["isSupportInformationTypeCall"];

    // Group 2
    isSupportInformationTypeTelegram = map["isSupportInformationTypeTelegram"];
    isSupportInformationTypeSkype = map["isSupportInformationTypeSkype"];
    isSupportInformationTypeSnapchat = map["isSupportInformationTypeSnapchat"];
    isSupportInformationTypeLine = map["isSupportInformationTypeLine"];
    isSupportInformationTypeLinkedIn = map["isSupportInformationTypeLinkedIn"];
    isSupportInformationTypeInstagram =
        map["isSupportInformationTypeInstagram"];
    isSupportInformationTypeMessenger =
        map["isSupportInformationTypeMessenger"];
    isSupportInformationTypeWhatsApp = map["isSupportInformationTypeWhatsApp"];

    // MARK: - === Other features 1 ===

    /// Turn the wrist to wake the screen
    isSupportWristBrightScreen = map["isSupportWristBrightScreen"];

    /// Do not disturb
    isSupportDoNotDisturbMode = map["isSupportDoNotDisturbMode"];

    /// Blood pressure level setting
    isSupportBloodPressureLevelSetting =
        map["isSupportBloodPressureLevelSetting"];

    /// Factory settings
    isSupportFactorySettings = map["isSupportFactorySettings"];

    /// Find the device
    isSupportFindDevice = map["isSupportFindDevice"];

    /// Find the phone
    isSupportFindPhone = map["isSupportFindPhone"];

    /// Anti-loss reminder
    isSupportAntiLostReminder = map["isSupportAntiLostReminder"];

    /// Sedentary reminder
    isSupportSedentaryReminder = map["isSupportSedentaryReminder"];

    // MARK: - === Other features 2 ===

    /// Encrypted data upload
    isSupportUploadDataEncryption = map["isSupportUploadDataEncryption"];

    /// Calls
    isSupportCall = map["isSupportCall"];

    /// ECG diagnosis
    isSupportECGDiagnosis = map["isSupportECGDiagnosis"];

    /// Tomorrow's weather
    isSupportTomorrowWeather = map["isSupportTomorrowWeather"];

    /// Today's weather
    isSupportTodayWeather = map["isSupportTodayWeather"];

    /// Search nearby
    isSupportSearchAround = map["isSupportSearchAround"];

    /// WeChat Sport
    isSupportWeChatSports = map["isSupportWeChatSports"];

    /// Skin color setting
    isSupportSkinColorSettings = map["isSupportSkinColorSettings"];

    // MARK: - === Other features 3 ===

    /// Temperature
    isSupportTemperature = map["isSupportTemperature"];

    /// Stress
    isSupportPressure = map["isSupportPressure"];

    /// Maximal oxygen uptake (VO2 max)
    isSupportVo2max = map["isSupportVo2max"];

    /// Music control
    isSupportMusicControl = map["isSupportMusicControl"];

    /// Theme
    isSupportTheme = map["isSupportTheme"];

    /// Electrode position
    isSupportElectrodePosition = map["isSupportElectrodePosition"];

    /// Blood pressure calibration
    isSupportBloodPressureCalibration =
        map["isSupportBloodPressureCalibration"];

    /// CVRR
    isSupportCVRR = map["isSupportCVRR"];

    /// Armpit temperature measurement
    isSupportAxillaryTemperatureMeasurement =
        map["isSupportAxillaryTemperatureMeasurement"];

    /// Temperature warning
    isSupportTemperatureAlarm = map["isSupportTemperatureAlarm"];

    // MARK: - === Other features 4 ===

    /// Temperature calibration
    isSupportTemperatureCalibration = map["isSupportTemperatureCalibration"];

    /// Edit the owner's information
    isSupportHostInfomationEdit = map["isSupportHostInfomationEdit"];

    /// Take a photo by hand
    isSupportManualPhotographing = map["isSupportManualPhotographing"];

    /// Shake to take a photo
    isSupportShakePhotographing = map["isSupportShakePhotographing"];

    /// Menstrual cycle
    isSupportFemalePhysiologicalCycle =
        map["isSupportFemalePhysiologicalCycle"];

    /// Watch faces
    isSupportWatchFace = map["isSupportWatchFace"];

    /// Contacts
    isSupportAddressBook = map["isSupportAddressBook"];

    /// Precise ECG result
    isECGResultsAccurate = map["isECGResultsAccurate"];

    // MARK: - Sport modes

    /// Mountain climbing
    isSupportMountaineering = map["isSupportMountaineering"];

    /// Football
    isSupportFootball = map["isSupportFootball"];

    /// Table tennis
    isSupportPingPang = map["isSupportPingPang"];

    /// Outdoor running
    isSupportOutdoorRunning = map["isSupportOutdoorRunning"];

    /// Indoor running
    isSupportIndoorRunning = map["isSupportIndoorRunning"];

    /// Outdoor walking
    isSupportOutdoorWalking = map["isSupportOutdoorWalking"];

    /// Indoor walking
    isSupportIndoorWalking = map["isSupportIndoorWalking"];

    /// Real-time monitoring mode
    isSupportRealTimeMonitoring = map["isSupportRealTimeMonitoring"];

    /// Badminton
    isSupportBadminton = map["isSupportBadminton"];

    /// Brisk walking
    isSupportWalk = map["isSupportWalk"];

    /// Swimming
    isSupportSwimming = map["isSupportSwimming"];

    /// Basketball
    isSupportPlayBall = map["isSupportPlayBall"];

    /// Rope skipping
    isSupportRopeSkipping = map["isSupportRopeSkipping"];

    /// Cycling
    isSupportRiding = map["isSupportRiding"];

    /// Fitness
    isSupportFitness = map["isSupportFitness"];

    /// Running
    isSupportRun = map["isSupportRun"];

    /// Indoor cycling
    isSupportIndoorRiding = map["isSupportIndoorRiding"];

    /// Stepper
    isSupportStepper = map["isSupportStepper"];

    /// Rowing machine
    isSupportRowingMachine = map["isSupportRowingMachine"];

    /// Sit-ups
    isSupportSitUps = map["isSupportSitUps"];

    /// Jumping
    isSupportJumping = map["isSupportJumping"];

    /// Weight training
    isSupportWeightTraining = map["isSupportWeightTraining"];

    /// Yoga
    isSupportYoga = map["isSupportYoga"];

    /// Hiking
    isSupportOnFoot = map["isSupportOnFoot"];

    // MARK: - === Additional features

    /// Sync real-time sport data
    isSupportSyncRealSportData = map["isSupportSyncRealSportData"];

    /// Start a heart rate measurement
    isSupportStartHeartRateMeasurement =
        map["isSupportStartHeartRateMeasurement"];

    /// Start a blood pressure measurement
    isSupportStartBloodPressureMeasurement =
        map["isSupportStartBloodPressureMeasurement"];

    /// Start a blood oxygen measurement
    isSupportStartBloodOxygenMeasurement =
        map["isSupportStartBloodOxygenMeasurement"];

    /// Start a body temperature measurement
    isSupportStartBodyTemperatureMeasurement =
        map["isSupportStartBodyTemperatureMeasurement"];

    /// Start a stress measurement
    isSupportStartPressureMeasurement =
        map["isSupportStartPressureMeasurement"];

    /// Start a respiratory rate measurement
    isSupportStartRespirationRateMeasurement =
        map["isSupportStartRespirationRateMeasurement"];

    /// Start a blood glucose measurement
    isSupportStartBloodGlucoseMeasurement =
        map["isSupportStartBloodGlucoseMeasurement"];

    /// Start an HRV measurement
    isSupportStartHRVMeasurement = map["isSupportStartHRVMeasurement"];

    /// Custom watch face
    isSupportCustomWatchface = map["isSupportCustomWatchface"];

    // =========

    /// Precise blood pressure measurement
    isSupportAccurateBloodPressureMeasurement =
        map["isSupportAccurateBloodPressureMeasurement"];

    /// SOS switch
    isSupportSOS = map["isSupportSOS"];

    /// Blood oxygen alarm
    isSupportBloodOxygenAlarm = map["isSupportBloodOxygenAlarm"];

    /// Upload precise blood pressure data in real time
    isSupportAccurateBloodPressureRealTimeDataUpload =
        map["isSupportAccurateBloodPressureRealTimeDataUpload"];

    /// Viber message push
    isSupportInformationTypeViber = map["isSupportInformationTypeViber"];

    /// Other message push
    isSupportInformationTypeOther = map["isSupportInformationTypeOther"];

    /// Swap the colors of a custom watch face
    isFlipCustomDialColor = map["isFlipCustomDialColor"];

    /// Five levels of watch brightness
    isSupportFiveSpeedBrightness = map["isSupportFiveSpeedBrightness"];

    // =============

    /// Vibration strength setting
    isSupportVibrationIntensitySetting =
        map["isSupportVibrationIntensitySetting"];

    /// Screen-on time setting
    isSupportScreenTimeSetting = map["isSupportScreenTimeSetting"];

    /// Screen brightness setting
    isSupportScreenBrightnessAdjust = map["isSupportScreenBrightnessAdjust"];

    /// Blood glucose measurement
    isSupportBloodGlucose = map["isSupportBloodGlucose"];

    /// Pause a sport
    isSupportSportPause = map["isSupportSportPause"];

    /// Whether a delay is supported when a sport disconnects
    isSupportMotionDelayDisconnect = map["isSupportMotionDelayDisconnect"];

    /// Reminder to drink water
    isSupportDrinkWaterReminder = map["isSupportDrinkWaterReminder"];

    /// Send a business card
    isSupportBusinessCard = map["isSupportBusinessCard"];

    /// Uric acid measurement
    isSupportUricAcid = map["isSupportUricAcid"];

    // MARK: - Sport modes 4

    /// Tennis
    isSupportVolleyball = map["isSupportVolleyball"];

    /// Kayaking
    isSupportKayak = map["isSupportKayak"];

    /// Roller skating
    isSupportRollerSkating = map["isSupportRollerSkating"];

    /// Tennis
    isSupportTennis = map["isSupportTennis"];

    /// Golf
    isSupportGolf = map["isSupportGolf"];

    /// Elliptical trainer
    isSupportEllipticalMachine = map["isSupportEllipticalMachine"];

    /// Dancing
    isSupportDance = map["isSupportDance"];

    /// Rock climbing
    isSupportRockClimbing = map["isSupportRockClimbing"];

    /// Aerobics
    isSupportAerobics = map["isSupportAerobics"];

    /// Other sports
    isSupportOtherSports = map["isSupportOtherSports"];

    /// Blood ketone measurement
    isSupportBloodKetone = map["isSupportBloodKetone"];

    /// Supports Alipay
    isSupportAliPay = map["isSupportAliPay"];

    /// Android bonding
    isSupportAndroidBind = map["isSupportAndroidBind"];

    /// Respiratory rate alert
    isSupportRespirationRateAlarm = map["isSupportRespirationRateAlarm"];

    /// Blood lipid measurement
    isSupportBloodFat = map["isSupportBloodFat"];

    /// Separate monitoring times (E200 measurement)
    isSupportIndependentMonitoringTime =
        map["isSupportIndependentMonitoringTime"];

    /// Upload of local recordings
    isSupportLocalRecordingFileUpload =
        map["isSupportLocalRecordingFileUpload"];

    /// Physiotherapy records
    isSupportPhysiotherapyRecords = map["isSupportPhysiotherapyRecords"];

    /// Whether Zoom message push is supported
    isSupportInformationTypeZoom = map["isSupportInformationTypeZoom"];

    /// Whether TikTok message push is supported
    isSupportInformationTypeTikTok = map["isSupportInformationTypeTikTok"];

    /// Whether KakaoTalk message push is supported
    isSupportInformationTypeKaKaoTalk =
        map["isSupportInformationTypeKaKaoTalk"];

    // MARK: -

    /// Whether sleep reminders are supported
    isSupportSleepReminder = map["isSupportSleepReminder"];

    /// Whether device specification settings are supported
    isSupportDeviceSpecificationsSetting =
        map["isSupportDeviceSpecificationsSetting"];

    /// Whether uploading sports recorded on the device is supported
    isSupportLocalSportDataUpload = map["isSupportLocalSportDataUpload"];
  }
}

// MARK: ===========  Health data  ===========

/// Health data types
class HealthDataType {
  static const step = 0; // Steps (steps, distance, calories)
  static const sleep = 1; // Sleep
  static const heartRate = 2; // Heart rate
  static const bloodPressure = 3; // Blood pressure
  static const combinedData = 4; // Combined data (body temperature, blood oxygen, respiratory rate, blood glucose and so on)
  static const invasiveComprehensiveData = 5; // Invasive data (blood lipids and uric acid)
  static const sportHistoryData = 6;
  static const bodyIndexData = 7; // Sport history
  static const historyWearData = 8; // The device's wearing history
}

/// Wearing state
class HistoryWearInfo {
  int startTimeStamp = 0;
  int wearType = 0;

  /// 0: put down, 1: charging, 2: worn
  HistoryWearInfo.fromJson(Map map) {
    if (map == null) return;

    // Read startTimeStamp (may be a String or an int)
    dynamic timeValue = map["startTimeStamp"];
    if (timeValue is String) {
      // Try to convert the string to an integer (for example "1620000000" -> 1620000000)
      startTimeStamp = int.tryParse(timeValue) ?? 0;
    } else if (timeValue is int) {
      startTimeStamp = timeValue;
    } else {
      startTimeStamp = 0; // Default for an invalid type
    }

    // Read wearType (may be a String or an int)
    dynamic typeValue = map["YCWearingType"];
    print("map: $map");
    if (typeValue is String) {
      wearType = int.tryParse(typeValue) ?? 0;
    } else if (typeValue is int) {
      wearType = typeValue;
    } else {
      wearType = 0; // Default for an invalid type
    }
  }

  @override
  String toString() {
    return "\nstartTimeStamp: $startTimeStamp, \wearType: $wearType";
  }
}

/// Steps
class StepDataInfo {
  int startTimeStamp = 0;
  int endTimeStamp = 0;

  int step = 0;
  int distance = 0;
  int calories = 0;

  StepDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];
      endTimeStamp = map["endTimeStamp"];

      step = map["step"];
      distance = map["distance"];
      calories = map["calories"];
    }
  }

  @override
  String toString() {
    return "\nstartTimeStamp: $startTimeStamp, \nendTimeStamp: $endTimeStamp, \n step:$step, \n distance: $distance, \ncalories= $calories";
  }
}

/// Sleep state
class SleepType {
  static const int deepSleep = 0xF1;
  static const int lightSleep = 0xF2;
  static const int rem = 0xF3;
  static const int awake = 0xF4;
}

/// Detailed sleep state
class SleepDetailDataInfo {
  /// Start time
  int startTimeStamp = 0;

  /// Duration
  int duration = 0;

  /// Type, compare with SleepType
  int sleepType = 0;

  SleepDetailDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];
      duration = map["duration"];
      sleepType = map["sleepType"];
    }
  }

  @override
  String toString() {
    return "\nstartTimeStamp: $startTimeStamp, duration: $duration, sleepType: $sleepType\n";
  }
}

/// Sleep information
class SleepDataInfo {
  /// Tells old and new sleep data apart
  bool isNewSleepProtocol = false;

  /// Start time
  int startTimeStamp = 0;

  /// End time
  int endTimeStamp = 0;

  /// Deep sleep
  int deepSleepSeconds = 0;

  /// Light sleep
  int lightSleepSeconds = 0;

  /// rem
  int remSleepSeconds = 0;

  /// Detailed data
  List<SleepDetailDataInfo> list = [];

  SleepDataInfo.fromJson(Map map) {
    if (map != null) {
      isNewSleepProtocol = map["isNewSleepProtocol"];

      startTimeStamp = map["startTimeStamp"];
      endTimeStamp = map["endTimeStamp"];

      deepSleepSeconds = map["deepSleepSeconds"];
      lightSleepSeconds = map["lightSleepSeconds"];
      remSleepSeconds = map["remSleepSeconds"];

      final detail = map["detail"];
      if (detail is List) {
        final listInfo = detail;
        for (var element in listInfo) {
          final detailInfo = SleepDetailDataInfo.fromJson(element);
          list.add(detailInfo);
        }
      }
    }
  }

  @override
  String toString() {
    var detail = "[ ";
    for (var element in list) {
      detail += element.toString();
    }
    detail += "]";
    return "\n isNewSleep: $isNewSleepProtocol, \nstartTimeStamp: $startTimeStamp, \nendTimeStamp: $endTimeStamp, \ndeepSleepSeconds: $deepSleepSeconds, \nlightSleepSeconds: $lightSleepSeconds, \nremSleepSeconds:$remSleepSeconds, \ndetail: $detail";
  }
}

/// Heart rate data
class HeartRateDataInfo {
  int startTimeStamp = 0;
  int heartRate = 0;

  HeartRateDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];
      heartRate = map["heartRate"];
    }
  }

  @override
  String toString() {
    return "\n startTimeStamp: $startTimeStamp, \n heartRate:$heartRate \n";
  }
}

/// How the health data was measured
class HealthDataMeasureMode {
  /// Single measurement
  static const int single = 0;

  /// Automatic monitoring
  static const int monitor = 1;

  /// Measured by an external module
  static const int inflated = 2;
}

/// Blood pressure data
class BloodPressureDataInfo {
  /// Start time (seconds)
  int startTimeStamp = 0;

  /// Systolic pressure
  int systolicBloodPressure = 0;

  /// Diastolic pressure
  int diastolicBloodPressure = 0;

  /// Same as HealthDataMeasureMode
  int mode = 0;

  BloodPressureDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];
      systolicBloodPressure = map["systolicBloodPressure"];
      diastolicBloodPressure = map["diastolicBloodPressure"];
      mode = map["mode"];
    }
  }

  @override
  String toString() {
    return "\n startTimeStamp: $startTimeStamp, \n systolicBloodPressure:$systolicBloodPressure\n diastolicBloodPressure: $diastolicBloodPressure \n mode: $mode";
  }
}

/// Combined data
class CombinedDataDataInfo {
  int startTimeStamp = 0;
  int step = 0;
  int heartRate = 0;
  int systolicBloodPressure = 0;
  int diastolicBloodPressure = 0;

  int bloodOxygen = 0;
  int respirationRate = 0;
  int hrv = 0;
  int cvrr = 0;

  double bloodGlucose = 0;
  double fat = 0;
  double temperature = 0;

  /// The ring's own stress index from its history, 1 to 100, higher is more
  /// stress. SVARA only: null for PRANA, and when the ring stored none.
  int? stress;

  CombinedDataDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];

      // This parameter is not needed, so it is commented out for now
      // step = map["step"];
      // heartRate = map["heartRate"];
      // systolicBloodPressure = map["systolicBloodPressure"];
      // diastolicBloodPressure = map["diastolicBloodPressure"];

      bloodOxygen = map["bloodOxygen"];
      respirationRate = map["respirationRate"];
      hrv = map["hrv"];
      cvrr = map["cvrr"];

      final bloodGlucoseValue = map["bloodGlucose"];
      final fatValue = map["fat"];
      final temperatureValue = map["temperature"];

      if (bloodGlucoseValue is String) {
        bloodGlucose = double.parse(bloodGlucoseValue);
      }

      if (fatValue is String) {
        fat = double.parse(fatValue);
      }

      if (temperatureValue is String) {
        temperature = double.parse(temperatureValue);
      }
    }
  }

  @override
  String toString() {
    return "\n startTimeStamp: $startTimeStamp\n bloodOxygen: $bloodOxygen\n respirationRate:$respirationRate\n bloodGlucose: $bloodGlucose\n fat: $fat\n temperature: $temperature\n hrv: $hrv\n cvrr:$cvrr";
  }
}

/// Body recovery index data
class BodyIndexDataInfo {
  String? startTimeStamp;
  String? endTimeStamp;
  String? loadIndex;
  String? hrvIndex;
  String? bodyIndex;
  String? sympatheticActivityIndex;
  String? sdnHrv;
  String? pressureIndex;
  String? vo2Max;

  BodyIndexDataInfo({
    this.startTimeStamp,
    this.endTimeStamp,
    this.loadIndex,
    this.hrvIndex,
    this.bodyIndex,
    this.sympatheticActivityIndex,
    this.sdnHrv,
    this.pressureIndex,
    this.vo2Max,
  });

  factory BodyIndexDataInfo.fromJson(Map<Object?, Object?> json) =>
      BodyIndexDataInfo(
        startTimeStamp: json["startTimeStamp"].toString(),
        endTimeStamp: json["endTimeStamp"].toString(),
        loadIndex: json["loadIndex"].toString(),
        hrvIndex: json["hrvIndex"].toString(),
        bodyIndex: json["bodyIndex"].toString(),
        sympatheticActivityIndex: json["sympatheticActivityIndex"].toString(),
        sdnHrv: json["sdnHRV"].toString(),
        pressureIndex: json["pressureIndex"].toString(),
        vo2Max: json["vo2max"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "startTimeStamp": startTimeStamp,
        "endTimeStamp": endTimeStamp,
        "loadIndex": loadIndex,
        "hrvIndex": hrvIndex,
        "bodyIndex": bodyIndex,
        "sympatheticActivityIndex": sympatheticActivityIndex,
        "sdnHRV": sdnHrv,
        "pressureIndex": pressureIndex,
        "vo2max": vo2Max,
      };

  @override
  String toString() {
    return "\n startTimeStamp: $startTimeStamp\n endTimeStamp: $endTimeStamp\n loadIndex:$loadIndex\n hrvIndex: $hrvIndex\n bodyIndex: $bodyIndex\n sympatheticActivityIndex: $sympatheticActivityIndex\n sdnHrv: $sdnHrv\n pressureIndex:$pressureIndex\n vo2max:$vo2Max";
  }
}

/// Combined invasive data
class InvasiveComprehensiveDataInfo {
  /// Timestamp
  int startTimeStamp = 0;

  /// Blood glucose measurement mode, HealthDataMeasureMode
  int bloodGlucoseMode = 0;

  /// Blood glucose value
  double bloodGlucose = 0.0;

  /// Uric acid mode, HealthDataMeasureMode
  int uricAcidMode = 0;

  /// Uric acid
  int uricAcid = 0;

  /// Blood ketone mode, HealthDataMeasureMode
  int bloodKetoneMode = 0;

  /// Blood ketones
  double bloodKetone = 0.0;

  /// Blood lipid mode, HealthDataMeasureMode
  int bloodFatMode = 0;

  /// Total cholesterol
  double totalCholesterol = 0.0;

  /// HDL cholesterol
  double hdlCholesterol = 0.0;

  /// LDL cholesterol
  double ldlCholesterol = 0.0;

  /// Triglycerides
  double triglycerides = 0.0;

  /// Constructor
  InvasiveComprehensiveDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];

      bloodGlucoseMode = map["bloodGlucoseMode"];
      bloodGlucose = double.parse(map["bloodGlucose"]);

      uricAcidMode = map["uricAcidMode"];
      uricAcid = map["uricAcid"];

      bloodKetoneMode = map["bloodKetoneMode"];
      bloodKetone = double.parse(map["bloodKetone"]);

      bloodFatMode = map["bloodFatMode"];
      totalCholesterol = double.parse(map["totalCholesterol"]);
      hdlCholesterol = double.parse(map["hdlCholesterol"]);
      ldlCholesterol = double.parse(map["ldlCholesterol"]);
      triglycerides = double.parse(map["triglycerides"]);
    }
  }

  @override
  String toString() {
    return "\nstartTimeStamp: $startTimeStamp\nbloodGlucoseMode: $bloodGlucoseMode\nbloodGlucose: $bloodGlucose\nuricAcidMode: $uricAcidMode\nuricAcid: $uricAcid\nbloodKetoneMode: $bloodKetoneMode,\nbloodKetone: $bloodKetone,\nbloodFatMode: $bloodFatMode,\ntotalCholesterol: $totalCholesterol,\nhdlCholesterol: $hdlCholesterol,\nldlCholesterol: $ldlCholesterol,\ntriglycerides: $triglycerides";
  }
}

/// Sport types
class DeviceSportType {
  static const int none = 0; // Reserved
  static const int run = 0x01; // Running (outdoor)
  static const int swimming = 0x02; // Swimming
  static const int riding = 0x03; // Outdoor cycling
  static const int fitness = 0x04; // Fitness

  static const int ropeskipping = 0x06; // Rope skipping
  static const int playball = 0x07; // Basketball (ball games)
  static const int walk = 0x08; // Brisk walking
  static const int badminton = 0x09; // Badminton

  static const int football = 0x0A; // Football
  static const int mountaineering = 0x0B; // Mountain climbing
  static const int pingPang = 0x0C; // Table tennis
  static const int freeMode = 0x0D; // Free mode
  static const int indoorRunning = 0x0E; // Indoor running
  static const int outdoorRunning = 0x0F; // Outdoor running
  static const int outdoorWalking = 0x10; // Outdoor walking
  static const int indoorWalking = 0x11; // Indoor walking
  static const int runMode = 0x12; // Walking and running mode
  static const int indoorRiding = 0x13; // Indoor cycling
  static const int stepper = 0x14; // Stepper
  static const int rowingMachine = 0x15; // Rowing machine
  static const int realTimeMonitoring = 0x16; // Real-time monitoring
  static const int situps = 0x17; // Sit-ups
  static const int jumping = 0x18; // Jumping
  static const int weightTraining = 0x19; // Weight training
  static const int yoga = 0x1A; // Yoga

  static const int onfoot = 0x1B; // Hiking
  static const int volleyball = 0x1C; // Volleyball
  static const int kayak = 0x1D; // Kayaking
  static const int rollerSkating = 0x1E; // Roller skating
  static const int tennis = 0x1F; // Tennis
  static const int golf = 0x20; // Golf
  static const int ellipticalMachine = 0x21; // Elliptical trainer
  static const int dance = 0x22; // Dancing
  static const int rockClimbing = 0x23; // Rock climbing
  static const int aerobics = 0x24; // Aerobics
  static const int otherSports = 0x25; // Other sports
}

/// How the sport was started
class DeviceSportModeStartMethod {
  static const int app = 0;
  static const int device = 1;
}

/// Sport state
enum DeviceSportState {
  stop, // Stop
  start, // Start
  pause, // Pause
  continueSport, // Continue
}

/// Sport information
class SportModeDataInfo {
  /// Start timestamp (seconds)
  int startTimeStamp = 0;

  /// End timestamp (seconds)
  int endTimeStamp = 0;

  /// How the sport was started, DeviceSportModeStartMethod
  int flag = 0;

  /// Type of sport, DeviceSportType
  int sportType = 0;

  /// Sport time
  int sportTime = 0;

  /// Steps (steps)
  int step = 0;

  /// Distance (meters)
  int distance = 0;

  /// Calories (kcal)
  int calories = 0;

  /// Heart rate
  int heartRate = 0;

  /// Lowest heart rate
  int minimumHeartRate = 0;

  /// Highest heart rate
  int maximumHeartRate = 0;

  SportModeDataInfo.fromJson(Map map) {
    if (map != null) {
      startTimeStamp = map["startTimeStamp"];
      endTimeStamp = map["endTimeStamp"];
      flag = map["flag"];
      sportType = map["sportType"];
      sportTime = map["sportTime"];
      step = map["step"];
      distance = map["distance"];
      calories = map["calories"];
      heartRate = map["heartRate"];
      minimumHeartRate = map["minimumHeartRate"];
      maximumHeartRate = map["maximumHeartRate"];
    }
  }

  @override
  String toString() {
    return "startTimeStamp: $startTimeStamp, \nendTimeStamp: $endTimeStamp, \nstep: $step, \ndistance: $distance, \ncalories: $calories, \nsport: $sportType, \nflag: $flag, \nheartRate: $heartRate, \nsportTime: $sportTime, \nminimumHeartRate: $minimumHeartRate, \nmaximumHeartRate: $maximumHeartRate";
  }
}

// ================  Device information ================

/// Kind of device
enum DeviceType { watch, ring, touchRing, bodyTemperatureSticker, ecgStickers }

/// The device's battery state
enum DeviceBatteryState {
  normal,
  low,
  charging,
  full,
}

class DeviceBasicInfo {
  /// Device id
  int deviceID = 0;

  /// Device category
  DeviceType deviceType = DeviceType.watch;

  /// Battery state
  DeviceBatteryState batteryStatus = DeviceBatteryState.normal;

  /// Battery level
  int batteryPower = 0;

  /// Major firmware version
  int firmwareMajorVersion = 0;

  /// Minor firmware version
  int firmwareSubVersion = 0;

  /// Firmware version to show
  String get firmwareVersion {
    return "$firmwareMajorVersion.${firmwareSubVersion.toString().padLeft(2, '0')}";
  }

  /// Constructor
  DeviceBasicInfo.fromJson(Map map) {
    if (map != null && map.isNotEmpty) {
      deviceID = map["deviceID"];
      int deviceTypeValue = map["deviceType"];
      deviceType = DeviceType.values[deviceTypeValue];

      // Charging state
      int batteryStatusValue = map["batteryStatus"];
      batteryStatus = DeviceBatteryState.values[batteryStatusValue];

      batteryPower = map["batteryPower"];
      firmwareMajorVersion = map["firmwareMajorVersion"];
      firmwareSubVersion = map["firmwareSubVersion"];
    }
  }

  @override
  String toString() {
    return "deviceID: $deviceID, \ndeviceType:$deviceType, \nbatteryStatus: $batteryStatus, \nbatteryPower: $batteryPower, \nfirmwareVersion:$firmwareVersion\n";
  }
}

/// The user's gender
enum DeviceUserGender { male, female }

/// Skin color
enum DeviceSkinColorLevel {
  white,
  whiteYellow,
  yellow,
  brown,
  darkBrown,
  black,
  other
}

/// Unit of distance
enum DeviceDistanceUnit { km, mile }

/// Unit of weight
enum DeviceWeightUnit { kg, lb }

/// Unit of temperature
enum DeviceTemperatureUnit { celsius, fahrenheit }

/// Time format
enum DeviceTimeFormat { h24, h12 }

/// Unit of blood glucose or blood lipids
enum DeviceBloodGlucoseOrBloodFatUnit {
  millimolePerLiter,
  milligramsPerDeciliter
}

/// Unit of uric acid umol/l mg/dl
enum DeviceUricAcidUnit { microMolePerLiter, milligramsPerDeciliter }

/// Language type
class DeviceLanguageType {
  static const int english = 0x00;
  static const int chineseSimplified = 0x01;
  static const int russian = 0x02;
  static const int german = 0x03;
  static const int french = 0x04;
  static const int japanese = 0x05;
  static const int spanish = 0x06;
  static const int italian = 0x07;
  static const int portuguese = 0x08;
  static const int korean = 0x09;
  static const int poland = 0x0A;
  static const int malay = 0x0B;
  static const int chineseTradition = 0x0C;
  static const int thai = 0x0D;
  static const int vietnamese = 0x0F;
  static const int hungarian = 0x10;
  static const int arabic = 0x1A;
  static const int greek = 0x1B;
  static const int malaysian = 0x1C;
  static const int hebrew = 0x1D;
  static const int finnish = 0x1E;
  static const int czech = 0x1F;

  static const int croatian = 0x20;

  static const int persian = 0x24;

  static const int ukrainian = 0x27;
  static const int turkish = 0x28;

  static const int danish = 0x2B;
  static const int swedish = 0x2C;
  static const int norwegian = 0x2D;

  static const int romanian = 0x32;

  static const int slovak = 0x34;
}

/// Days of the week to repeat on
class DeviceWeekDay {
  static const int monday = 1 << 0;
  static const int tuesday = 1 << 1;
  static const int wednesday = 1 << 2;
  static const int thursday = 1 << 3;
  static const int friday = 1 << 4;
  static const int saturday = 1 << 5;
  static const int sunday = 1 << 6;
}

/// Left or right hand
enum DeviceWearingPositionType { left, right }

/// Watch face information
class DeviceThemeInfo {
  /// Total
  int count = 0;

  /// Index
  int index = 0;

  DeviceThemeInfo(this.count, this.index);

  DeviceThemeInfo.fromJson(Map map) {
    index = map["index"];
    count = map["count"];
  }

  @override
  String toString() {
    return "DeviceThemeInfo - count: $count, index: $index";
  }
}

/// Message push types
enum DeviceInfoPushType {
  // Group 1
  call,
  sms,
  email,
  wechat,
  qq,
  weibo,
  facebook,
  twitter,

  // Group 2
  messenger,
  whatsAPP,
  linkedIn,
  instagram,
  skype,
  line,
  snapchat,
  telegram,

  // Group 3
  other,
  viber,
  zoom,
  tiktok,
  kaKaoTalk,
}

/// Notification type
enum AndroidDevicePushNotificationType {
  call,
  sms,
  email,
  app, // Note: this relates to "other" and depends on the firmware the watch supports.
  qq,
  wechat,
  weibo,
  twitter,
  facebook,
  messenger,
  whatsAPP,
  linkedIn,
  instagram,
  skype,
  line,
  snapchat,
  declineCall,
  missedCall,
  telegram,
  viber,
  other
}

/// Device actions
enum DeviceSystemOperator {
  shutDown,
  transportation,
  resetRestart,
}

/// Blood glucose calibration mode
enum DeviceBloodGlucoseCalibrationaMode { beforeMeal, afterMeal }

/// Weather
enum DeviceWeatherDay {
  today,
  tomorrow,
}

/// Weather type
enum DeviceWeatherType {
  unKnow,
  sunny,
  cloudy,
  wind,
  rain,
  snow,
  foggy,
}

/// Waveform upload control
enum YCWaveUploadState { off, uploadWithOutSerialnumber, uploadSerialnumber }

enum YCWaveDataType {
  ppg,
  ecg,
  multiAxisSensor,
  ambientLight,
  multiChannelPPG, // Multi-channel PPG

  hengAiBPData, // Hengai Gaoke blood pressure data, passed through
  hengAiPressure, // Hengai Gaoke emotional stress data, passed through
  hengAiMultiBOData // Multi-channel optical waveform (blood oxygen)
}

extension rawValue on DeviceWeatherType {
  int getRawValue(DeviceWeatherType type) {
    switch (type) {
      case DeviceWeatherType.unKnow:
        return 0;

      default:
        return 0;
    }
  }
}

/// Business card type
class DeviceBusinessCardType {
  static const int wechat = 0;
  static const int qq = 1;
  static const int facebook = 2;
  static const int twitter = 3;
  static const int whatsApp = 4;
  static const int instagram = 5;

  static const int snCode = 0xF0;
  static const int staticCode = 0xF1;
  static const int dynamicCode = 0xF2;
}

/// Photo state changed
enum DeviceControlPhotoState {
  exit, // Leave photo mode
  enter, // Enter photo mode
  photo, // Take the photo
}

/// Device control state
enum DeviceControlState {
  stop,
  start,
}

/// One-tap measurement type
enum DeviceAppControlMeasureHealthDataType {
  heartRate, // Heart rate
  bloodPressure, // Blood pressure
  bloodOxygen, // Blood oxygen
  respirationRate, // Respiratory rate
  bodyTemperature, // Body temperature
  bloodGlucose, // Blood glucose
  uricAcid, // Uric acid
  bloodKetone, // Blood ketones
  eda,
  bloodFat,
  hrv,
  ppg,
  pressure, // Stress
  vo2max, // Maximal oxygen uptake (VO2 max)
}

/// The device's real-time data types (except for step, the others are normally not needed)
enum DeviceRealTimeDataType {
  step,
  heartRate,
  bloodOxygen,
  bloodPressure,
  hrv,
  respirationRate,
  sportMode,
  combinedData,
}

/// ECG diagnosis
class DeviceECGResult {
  int hearRate = 0;
  int qrsType = 0;
  bool afFlag = false;

  double? heavyLoad;
  double? pressure;
  double? body;
  double? hrvNorm;
  double? sympatheticActivityIndex;
  int? respiratoryRate;

  DeviceECGResult();

  /// Convert the value
  DeviceECGResult.fromMap(Map map) {
    hearRate = map["hearRate"];
    qrsType = map["qrsType"];
    afFlag = map["afflag"];

    if (map.keys.contains("heavyLoad")) {
      heavyLoad = double.parse(map["heavyLoad"].toString());
      pressure = double.parse(map["pressure"].toString());
      body = double.parse(map["body"].toString());
      hrvNorm = double.parse(map["hrvNorm"].toString());
      sympatheticActivityIndex =
          double.parse(map["sympatheticActivityIndex"].toString());
      respiratoryRate = int.parse(map["respiratoryRate"].toString());
    }
  }

  @override
  String toString() {
    return "hearRate: $hearRate, \nafFlag: $afFlag, \nqrsType: $qrsType, \nheavyLoad: $heavyLoad, \npressure: $pressure, \nbody: $body, \nhrvNorm: $hrvNorm, \nsympatheticActivityIndex: $sympatheticActivityIndex, \nrespiratoryRate: $respiratoryRate";
  }
}

/// Historical data
enum DeviceCollectDataType {
  ecg,
  ppg,
}

/// Watch face information
class DeviceWatchInfo {
  /// Watch face id
  int dialID = 0;

  /// Version, a reserved parameter
  int version = 0;

  /// Number of packets in the watch face
  int blockCount = 0;

  /// Whether it can be deleted (not a preset watch face)
  bool isSupportDelete = false;

  /// Whether it is a custom watch face
  bool get isCustomDial => ((dialID >> 8) & 0x7FFFFF) == 0x7FFFFF;

  /// Whether it is the current watch face
  bool get isCurrentDial => blockCount == 0xFFFF;

  /// Most watch faces allowed
  int limitCount = 0;

  /// Number installed now
  int localCount = 0;

  /// Constructor
  DeviceWatchInfo.fromMap(Map map) {
    dialID = map["dialID"];
    version = map["version"];
    blockCount = map["blockCount"];
    isSupportDelete = map["isSupportDelete"];

    limitCount = map["limitCount"];
    localCount = map["localCount"];
  }

  @override
  String toString() {
    return "dialID: $dialID, blockCount: $blockCount,  isSupportDelete: $isSupportDelete, isCurrentDial: $isCurrentDial, isCustomDial: $isCustomDial, limitCount: $limitCount, localCount: $localCount";
  }
}

/// Thumbnail information of a custom watch face
class DeviceCustomWatchFaceDataInfo {
  /// Watch face width (pixels)
  int width = 0;

  /// Watch face height (pixels)
  int height = 0;

  /// Watch face size (bytes)
  int size = 0;

  /// Watch face corner radius (pixels)
  int radius = 0;

  /// Watch face thumbnail width (pixels)
  int thumbnailWidth = 0;

  /// Watch face thumbnail height (pixels)
  int thumbnailHeight = 0;

  /// Watch face thumbnail size (bytes)
  int thumbnailSize = 0;

  /// Watch face thumbnail radius (pixels)
  int thumbnailRadius = 0;

  DeviceCustomWatchFaceDataInfo.fromMap(Map map) {
    size = map["size"];
    width = map["width"];
    height = map["height"];
    radius = map["radius"];

    thumbnailSize = map["thumbnailSize"];
    thumbnailWidth = map["thumbnailWidth"];
    thumbnailHeight = map["thumbnailHeight"];
    thumbnailRadius = map["thumbnailRadius"];
  }

  @override
  String toString() {
    return "size: $size, width: $width, height: $height, radius: $radius, \nthumbnailSize: $thumbnailSize, thumbnailWidth: $thumbnailWidth, thumbnailHeight: $thumbnailWidth, thumbnailRadius: $thumbnailRadius";
  }
}

/// Screen type
enum DeviceScreenType {
  round, //  Round
  square // Square
}

/// The device's display information
class DeviceDisplayParametersInfo {
  /// Screen type
  DeviceScreenType screenType = DeviceScreenType.round;

  /// Width (pixels)
  int widthPixels = 0;

  /// Height (pixels)
  int heightPixels = 0;

  /// Corner radius (pixels)
  int filletRadiusPixels = 0;

  /// Thumbnail width (pixels)
  int thumbnailWidthPixels = 0;

  /// Thumbnail height (pixels)
  int thumbnailHeightPixels = 0;

  /// Thumbnail radius (pixels)
  int thumbnailRadiusPixels = 0;

  /// Constructor
  DeviceDisplayParametersInfo.fromMap(Map map) {
    int screenKind = map["screenType"];
    screenType = DeviceScreenType.values[screenKind];

    widthPixels = map["widthPixels"];
    heightPixels = map["heightPixels"];
    filletRadiusPixels = map["filletRadiusPixels"];

    thumbnailWidthPixels = map["thumbnailWidthPixels"];
    thumbnailHeightPixels = map["thumbnailHeightPixels"];
    thumbnailRadiusPixels = map["thumbnailRadiusPixels"];
  }

  @override
  String toString() {
    return "screenType: ${screenType.toString()}, widthPixels: $widthPixels, heightPixels: $heightPixels, filletRadiusPixels: $filletRadiusPixels, \nthumbnailWidthPixels: $thumbnailWidthPixels, thumbnailHeightPixels: $thumbnailHeightPixels, thumbnailRadiusPixels: $thumbnailRadiusPixels";
  }
}

/// Position of the time
enum DeviceWatchFaceTimePosition {
  top,
  bottom,
  left,
  right,
  leftTop,
  rightTop,
  leftBottom,
  rightBottom,
  center,
}

/// Contact information
class DeviceContactInfo {
  /// Name (at most six Chinese characters)
  String name = "";

  /// Phone number
  String phone = "";

  DeviceContactInfo(this.name, this.phone);

  /// Convert to a dictionary
  Map toJson() {
    return {
      "name": name,
      "phone": phone,
    };
  }

  @override
  String toString() {
    return "name: $name, phone: $phone";
  }
}

class AlarmClockInfo {
  int alarmHour = 0;
  int alarmType = 0;
  int alarmMin = 0;
  int alarmRepeat = 0;
  int alarmDelayTime = 0;

  AlarmClockInfo.fromJson(Map map) {
    if (map != null) {
      alarmHour = map["alarmHour"];
      alarmType = map["alarmType"];
      alarmMin = map["alarmMin"];
      alarmRepeat = map["alarmRepeat"];
      alarmDelayTime = map["alarmDelayTime"];
    }
  }

  @override
  String toString() {
    return "\nalarmHour: $alarmHour, \n";
  }
}

/// Brightness setting
enum DeviceDisplayBrightnessLevel {
  low,
  middle,
  high,
  automatic,
  lower,
  higher,
}

/// Timed reminder
enum DevicePeriodicReminderType {
  drinkWater, // Drink water
  takeMedicine // Reminder
}

/// Log type
enum LoggerType {
  appSdkLog, // SDK log
  jlDeviceLog, // JieLi log
  deviceLog // Device log
}
