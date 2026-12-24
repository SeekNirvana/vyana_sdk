//
//  YcProductPlugin + Query.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/8.
//

import UIKit
import Flutter
import YCProductSDK

// MARK: - Queries
extension YcProductPlugin {
    
    
    /// Query the basic information
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func queryDeviceBasicInfo(_ arguments: Any?, result: @escaping FlutterResult) {
        
        YCProduct.queryDeviceBasicInfo { state, response in
            
            let code = self.convertFlutterState(state)
            
            
            guard state == YCProductState.succeed,
                  let info = response as? YCDeviceBasicInfo else {
                
                result(["code": code, "data": [:]])
                return
            }
            
            let data = [
                "deviceID": info.deviceID,
                "deviceType": info.deviceType.rawValue,
                "batteryStatus": info.batterystatus.rawValue,
                "batteryPower": info.batteryPower,
                "firmwareMajorVersion": info.mcuFirmware.majorVersion,
                "firmwareSubVersion": info.mcuFirmware.subVersion
            ]
            
            result(["code": code, "data": data])
            
        }
    }
    
    /// Query the MAC address
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func queryDeviceMacAddress(_ arguments: Any?, result: @escaping FlutterResult) {
        
        YCProduct.queryDeviceMacAddress { state, response in
            
            let code = self.convertFlutterState(state)
            
            guard state == YCProductState.succeed,
                  let macaddress = response as? String else {
                
                result(["code": code, "data": ""])
                return
            }
            
            result(["code": code, "data": macaddress])
        }
    }
    
    /// Query the device model
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func queryDeviceModel(_ arguments: Any?, result: @escaping FlutterResult) {
        
        YCProduct.queryDeviceModel { state, response in
            
            let code = self.convertFlutterState(state)
            
            guard state == YCProductState.succeed,
                  let name = response as? String else {
                
                result(["code": code, "data": ""])
                return
            }
            
            result(["code": code, "data": name])
        }
    }
    
    /// Query the chip model
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func queryDeviceMCU(_ arguments: Any?, result: @escaping FlutterResult) {
        
        YCProduct.queryDeviceMCU { state, response in
            
            let code = self.convertFlutterState(state)
            
            guard state == .succeed,
                  let mcu = response as? YCDeviceMCUType else {
                
                result(["code": code, "data": 0])
                return
            }
            
            result(["code": code, "data": mcu.rawValue])
        }
    }
    
    
    /// Get the device's feature list
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func getDeviceFeature(_ arguments: Any?, result: @escaping FlutterResult) {
        resolveDeviceFeature(attemptsRemaining: 6, result: result)
    }

    /// Resolves the capability bitmap, polling until it looks populated.
    ///
    /// On iOS the support bitmap lives on the peripheral and is filled in by the
    /// SDK from advertisement/scan data and the post-connect handshake — unlike
    /// Android, where `isSupportFunction` is a live query. When the ring is
    /// reached via auto-reconnect (no fresh scan) or the query races the
    /// handshake, `supportItems` can briefly read back all-false. We retry for a
    /// few seconds and, if it never populates, report `unavailable` (rather than
    /// a bogus `succeed` with every flag false) so the Flutter layer can refresh.
    private func resolveDeviceFeature(attemptsRemaining: Int, result: @escaping FlutterResult) {

        guard let items = YCProduct.shared.currentPeripheral?.supportItems else {

            result(["code": PluginState.failed, "data": [:]])
            return
        }

        let deviceFeature = deviceFeatureMap(items)

        if deviceFeatureLooksPopulated(deviceFeature) {
            result(["code": PluginState.succeed, "data": deviceFeature])
            return
        }

        if attemptsRemaining <= 0 {
            result(["code": PluginState.unavailable, "data": deviceFeature])
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.resolveDeviceFeature(attemptsRemaining: attemptsRemaining - 1, result: result)
        }
    }

    /// A freshly-defaulted `supportItems` reports every flag as `false`; any
    /// `true` entry means the SDK has parsed real capability data for the device.
    private func deviceFeatureLooksPopulated(_ map: [String: Any]) -> Bool {
        return map.values.contains { ($0 as? Bool) == true }
    }

    private func deviceFeatureMap(_ items: YCProductFunctionSupportItems) -> [String: Any] {

        return [
            /// Blood pressure
            "isSupportBloodPressure": items.isSupportBloodPressure,
            
            /// Language setting
            "isSupportLanguageSettings": items.isSupportLanguageSettings,
            
            /// Message push (master switch)
            "isSupportInformationPush": items.isSupportInformationPush,
            
            /// Heart rate
            "isSupportHeartRate": items.isSupportHeartRate,
            
            /// OTA upgrade
            "isSupportOta": items.isSupportOta,
            
            /// Real-time data upload
            "isSupportRealTimeDataUpload": items.isSupportRealTimeDataUpload,
            
            /// Sleep
            "isSupportSleep": items.isSupportSleep,
            
            /// Steps
            "isSupportStep": items.isSupportStep,
            
            // MARK: - === Main features 2 ===
            
            /// Multiple sports
            "isSupportSport": items.isSupportSport,
            
            /// HRV
            "isSupportHRV": items.isSupportHRV,
            
            /// Respiratory rate
            "isSupportRespirationRate": items.isSupportRespirationRate,
            
            /// Blood oxygen
            "isSupportBloodOxygen": items.isSupportBloodOxygen,
            
            /// ECG history
            "isSupportHistoricalECG": items.isSupportHistoricalECG,
            
            /// Real-time ECG
            "isSupportRealTimeECG": items.isSupportRealTimeECG,
            
            /// Blood pressure alert
            "isSupportBloodPressureAlarm": items.isSupportBloodPressureAlarm,
            
            /// Heart rate alert
            "isSupportHeartRateAlarm": items.isSupportHeartRateAlarm,
            
            
            // MARK: - === Alarm types ====
            
            /// Number of alarms (alarmClockCount 0 means alarms are not supported)
            "isSupportAlarm": items.alarmClockCount > 0,
            
            /// Alarm type: wake up
            "isSupportAlarmTypeWakeUp": items.isSupportAlarmTypeWakeUp,
            
            /// Alarm type: wake up
            "isSupportAlarmTypeSleep": items.isSupportAlarmTypeSleep,
            
            /// Alarm type: exercise
            "isSupportAlarmTypeExercise": items.isSupportAlarmTypeExercise,
            
            /// Alarm type: take medicine
            "isSupportAlarmTypeMedicine": items.isSupportAlarmTypeMedicine,
            
            /// Alarm type: appointment
            "isSupportAlarmTypeAppointment": items.isSupportAlarmTypeAppointment,
            
            /// Alarm type: party
            "isSupportAlarmTypeParty": items.isSupportAlarmTypeParty,
            
            /// Alarm type: meeting
            "isSupportAlarmTypeMeeting": items.isSupportAlarmTypeMeeting,
            
            /// Alarm type: custom
            "isSupportAlarmTypeCustom": items.isSupportAlarmTypeCustom,
            
            
            // MARK: - === Message push ===
            
            // Group 1
            "isSupportInformationTypeTwitter": items.isSupportInformationTypeTwitter,
            "isSupportInformationTypeFacebook": items.isSupportInformationTypeFacebook,
            "isSupportInformationTypeWeiBo": items.isSupportInformationTypeWeiBo,
            "isSupportInformationTypeQQ": items.isSupportInformationTypeQQ,
            "isSupportInformationTypeWeChat": items.isSupportInformationTypeWeChat,
            "isSupportInformationTypeEmail": items.isSupportInformationTypeEmail,
            "isSupportInformationTypeSMS": items.isSupportInformationTypeSMS,
            "isSupportInformationTypeCall": items.isSupportInformationTypeCall,
            
            // Group 2
            "isSupportInformationTypeTelegram": items.isSupportInformationTypeTelegram,
            "isSupportInformationTypeSkype": items.isSupportInformationTypeSkype,
            "isSupportInformationTypeSnapchat": items.isSupportInformationTypeSnapchat,
            "isSupportInformationTypeLine": items.isSupportInformationTypeLine,
            "isSupportInformationTypeLinkedIn": items.isSupportInformationTypeLinkedIn,
            "isSupportInformationTypeInstagram": items.isSupportInformationTypeInstagram,
            "isSupportInformationTypeMessenger": items.isSupportInformationTypeMessenger,
            "isSupportInformationTypeWhatsApp": items.isSupportInformationTypeWhatsApp,
            
            // MARK: - === Other features 1 ===
            
            /// Turn the wrist to wake the screen
            "isSupportWristBrightScreen": items.isSupportWristBrightScreen,
            
            /// Do not disturb
            "isSupportDoNotDisturbMode": items.isSupportDoNotDisturbMode,
            
            /// Blood pressure level setting
            "isSupportBloodPressureLevelSetting": items.isSupportBloodPressureLevelSetting,
            
            /// Factory settings
            "isSupportFactorySettings": items.isSupportFactorySettings,
            
            /// Find the device
            "isSupportFindDevice": items.isSupportFindDevice,
            
            /// Find the phone
            "isSupportFindPhone": items.isSupportFindPhone,
            
            /// Anti-loss reminder
            "isSupportAntiLostReminder": items.isSupportAntiLostReminder,
            
            /// Sedentary reminder
            "isSupportSedentaryReminder": items.isSupportSedentaryReminder,
            
            // MARK: - === Other features 2 ===
            
            /// Encrypted data upload
            "isSupportUploadDataEncryption": items.isSupportUploadDataEncryption,
            
            /// Calls
            "isSupportCall": items.isSupportCall,
            
            /// ECG diagnosis
            "isSupportECGDiagnosis": items.isSupportECGDiagnosis,
            
            /// Tomorrow's weather
            "isSupportTomorrowWeather": items.isSupportTomorrowWeather,
            
            /// Today's weather
            "isSupportTodayWeather": items.isSupportTodayWeather,
            
            /// Search nearby
            "isSupportSearchAround": items.isSupportSearchAround,
            
            /// WeChat Sport
            "isSupportWeChatSports": items.isSupportWeChatSports,
            
            /// Skin color setting
            "isSupportSkinColorSettings": items.isSupportSkinColorSettings,
            
            
            // MARK: - === Other features 3 ===
            
            /// Temperature
            "isSupportTemperature": items.isSupportTemperature,
            
            /// Stress
            "isSupportPressure": items.isSupportPressure,

            /// Maximal oxygen uptake (VO2 max)
            "isSupportVo2max": items.isSupportVo2max,
   
            /// Music control
            "isSupportMusicControl": items.isSupportMusicControl,
            
            /// Theme
            "isSupportTheme": items.isSupportTheme,
            
            /// Electrode position
            "isSupportElectrodePosition": items.isSupportElectrodePosition,
            
            /// Blood pressure calibration
            "isSupportBloodPressureCalibration": items.isSupportBloodPressureCalibration,
            
            /// CVRR
            "isSupportCVRR": items.isSupportCVRR,
            
            /// Armpit temperature measurement
            "isSupportAxillaryTemperatureMeasurement": items.isSupportAxillaryTemperatureMeasurement,
            
            /// Temperature warning
            "isSupportTemperatureAlarm": items.isSupportTemperatureAlarm,
            
            // MARK: - === Other features 4 ===
            
            /// Temperature calibration
            "isSupportTemperatureCalibration": items.isSupportTemperatureCalibration,
            
            /// Edit the owner's information
            "isSupportHostInfomationEdit": items.isSupportHostInfomationEdit,
            
            /// Take a photo by hand
            "isSupportManualPhotographing": items.isSupportManualPhotographing,
            
            /// Shake to take a photo
            "isSupportShakePhotographing": items.isSupportShakePhotographing,
            
            /// Menstrual cycle
            "isSupportFemalePhysiologicalCycle": items.isSupportFemalePhysiologicalCycle,
            
            /// Watch faces
            "isSupportWatchFace": items.isSupportWatchFace,
            
            /// Contacts
            "isSupportAddressBook": items.isSupportAddressBook,
            
            /// Precise ECG result
            "isECGResultsAccurate": items.isECGResultsAccurate,
            
            
            // MARK: - Sport modes
            
            /// Mountain climbing
            "isSupportMountaineering": items.isSupportMountaineering,
            
            /// Football
            "isSupportFootball": items.isSupportFootball,
            
            /// Table tennis
            "isSupportPingPang": items.isSupportPingPang,
            
            /// Outdoor running
            "isSupportOutdoorRunning": items.isSupportOutdoorRunning,
            
            /// Indoor running
            "isSupportIndoorRunning": items.isSupportIndoorRunning,
            
            /// Outdoor walking
            "isSupportOutdoorWalking": items.isSupportOutdoorWalking,
            
            /// Indoor walking
            "isSupportIndoorWalking": items.isSupportIndoorWalking,
            
            /// Real-time monitoring mode
            "isSupportRealTimeMonitoring": items.isSupportRealTimeMonitoring,
            
            /// Badminton
            "isSupportBadminton": items.isSupportBadminton,
            
            /// Brisk walking
            "isSupportWalk": items.isSupportWalk,
            
            /// Swimming
            "isSupportSwimming": items.isSupportSwimming,
            
            /// Basketball
            "isSupportPlayBall": items.isSupportPlayball,
            
            /// Rope skipping
            "isSupportRopeSkipping": items.isSupportRopeskipping,
            
            /// Cycling
            "isSupportRiding": items.isSupportRiding,
            
            /// Fitness
            "isSupportFitness": items.isSupportFitness,
            
            /// Running
            "isSupportRun": items.isSupportRun,
            
            /// Indoor cycling
            "isSupportIndoorRiding": items.isSupportIndoorRiding,
            
            /// Stepper
            "isSupportStepper": items.isSupportStepper,
            
            /// Rowing machine
            "isSupportRowingMachine": items.isSupportRowingMachine,
            
            /// Sit-ups
            "isSupportSitUps": items.isSupportSitups,
            
            /// Jumping
            "isSupportJumping": items.isSupportJumping,
            
            /// Weight training
            "isSupportWeightTraining": items.isSupportWeightTraining,
            
            /// Yoga
            "isSupportYoga": items.isSupportYoga,
            
            /// Hiking
            "isSupportOnFoot": items.isSupportOnfoot,
            
            // MARK: - === Additional features
            
            /// Sync real-time sport data
            "isSupportSyncRealSportData": items.isSupportSyncRealSportData,
            
            /// Start a heart rate measurement
            "isSupportStartHeartRateMeasurement": items.isSupportStartHeartRateMeasurement,
            
            /// Start a blood pressure measurement
            "isSupportStartBloodPressureMeasurement": items.isSupportStartBloodPressureMeasurement,
            
            /// Start a blood oxygen measurement
            "isSupportStartBloodOxygenMeasurement": items.isSupportStartBloodOxygenMeasurement,
            
            /// Start a body temperature measurement
            "isSupportStartBodyTemperatureMeasurement": items.isSupportStartBodyTemperatureMeasurement,

            /// Start a stress measurement
            "isSupportStartPressureMeasurement": items.isSupportStartPressureMeasurement,
            
            /// Start a respiratory rate measurement
            "isSupportStartRespirationRateMeasurement": items.isSupportStartRespirationRateMeasurement,

            /// Start a blood glucose measurement
            "isSupportStartBloodGlucoseMeasurement": items.isSupportStartBloodGlucoseMeasurement,

            /// Start an HRV measurement
            "isSupportStartHRVMeasurement": items.isSupportStartHRVMeasurement,
            
            /// Custom watch face
            "isSupportCustomWatchface": items.isSupportCustomWatchface,
            
            // =========
            
            /// Precise blood pressure measurement
            "isSupportAccurateBloodPressureMeasurement": items.isSupportAccurateBloodPressureMeasurement,
            
            /// SOS switch
            "isSupportSOS": items.isSupportSOS,
            
            /// Blood oxygen alarm
            "isSupportBloodOxygenAlarm": items.isSupportBloodOxygenAlarm,
            
            /// Upload precise blood pressure data in real time
            "isSupportAccurateBloodPressureRealTimeDataUpload": items.isSupportAccurateBloodPressureRealTimeDataUpload,
            
            /// Viber message push
            "isSupportInformationTypeViber": items.isSupportInformationTypeViber,
            
            /// Other message push
            "isSupportInformationTypeOther": items.isSupportInformationTypeOther,
            
            /// Swap the colors of a custom watch face
            "isFlipCustomDialColor": items.isFlipCustomDialColor,
            
            /// Five levels of watch brightness
            "isSupportFiveSpeedBrightness": items.isSupportFiveSpeedBrightness,
            
            
            // =============
            
            /// Vibration strength setting
            "isSupportVibrationIntensitySetting": items.isSupportVibrationIntensitySetting,
            
            /// Screen-on time setting
            "isSupportScreenTimeSetting": items.isSupportScreenTimeSetting,
            
            /// Screen brightness setting
            "isSupportScreenBrightnessAdjust": items.isSupportScreenBrightnessAdjust,
            
            /// Blood glucose measurement
            "isSupportBloodGlucose": items.isSupportBloodGlucose,
            
            /// Pause a sport
            "isSupportSportPause": items.isSupportSportPause,

            /// Whether a delay is supported when a sport disconnects
            "isSupportMotionDelayDisconnect": items.isSupportMotionDelayDisconnect,
            
            /// Reminder to drink water
            "isSupportDrinkWaterReminder": items.isSupportDrinkWaterReminder,
            
            /// Send a business card
            "isSupportBusinessCard": items.isSupportBusinessCard,
            
            /// Uric acid measurement
            "isSupportUricAcid": items.isSupportUricAcid,
            
            
            // MARK: - Sport modes 4
            
            /// Tennis
            "isSupportVolleyball": items.isSupportVolleyball,
            
            /// Kayaking
            "isSupportKayak": items.isSupportKayak,
            
            /// Roller skating
            "isSupportRollerSkating": items.isSupportRollerSkating,
            
            /// Tennis
            "isSupportTennis": items.isSupportTennis,
            
            /// Golf
            "isSupportGolf": items.isSupportGolf,
            
            /// Elliptical trainer
            "isSupportEllipticalMachine": items.isSupportEllipticalMachine,
            
            /// Dancing
            "isSupportDance": items.isSupportDance,
            
            /// Rock climbing
            "isSupportRockClimbing": items.isSupportRockClimbing,
            
            
            /// Aerobics
            "isSupportAerobics": items.isSupportAerobics,
            
            /// Other sports
            "isSupportOtherSports": items.isSupportOtherSports,
            
            /// Blood ketone measurement
            "isSupportBloodKetone": items.isSupportBloodKetone,
            
            /// Supports Alipay
            "isSupportAliPay": items.isSupportAliPay,
            
            /// Android bonding
            "isSupportAndroidBind": items.isSupportAndroidBind,
            
            /// Respiratory rate alert
            "isSupportRespirationRateAlarm": items.isSupportRespirationRateAlarm,
            
            /// Blood lipid measurement
            "isSupportBloodFat": items.isSupportBloodFat,
            
            /// Separate monitoring times (E200 measurement)
            "isSupportIndependentMonitoringTime": items.isSupportIndependentMonitoringTime,
            
            /// Upload of local recordings
            "isSupportLocalRecordingFileUpload": items.isSupportLocalRecordingFileUpload,
            
            /// Physiotherapy records
            "isSupportPhysiotherapyRecords": items.isSupportPhysiotherapyRecords,
            
            /// Whether Zoom message push is supported
            "isSupportInformationTypeZoom": items.isSupportInformationTypeZoom,
            
            /// Whether TikTok message push is supported
            "isSupportInformationTypeTikTok": items.isSupportInformationTypeTikTok,
            
            /// Whether KakaoTalk message push is supported
            "isSupportInformationTypeKaKaoTalk": items.isSupportInformationTypeKakaoTalk,
            
            
            // MARK: -
            
            /// Whether sleep reminders are supported
            "isSupportSleepReminder": items.isSupportSleepRemider,
            
            /// Whether device specification settings are supported
            "isSupportDeviceSpecificationsSetting": items.isSupportDeviceSpecificationsSetting,
            
            /// Whether uploading sports recorded on the device is supported
            "isSupportLocalSportDataUpload": items.isSupportLocalSportDataUpload,
            
            /// Whether naps are supported
            "isSupportFewSleep": items.isSupportFewSleep,

        ]
    }
}
