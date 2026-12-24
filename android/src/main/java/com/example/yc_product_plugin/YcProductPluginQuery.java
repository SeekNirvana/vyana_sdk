package com.example.yc_product_plugin;


import androidx.annotation.NonNull;

import com.yucheng.ycbtsdk.Constants;
import com.yucheng.ycbtsdk.YCBTClient;
import com.yucheng.ycbtsdk.response.BleDataResponse;
import com.yucheng.ycbtsdk.utils.DeviceSupportFunctionUtil;
import com.yucheng.ycbtsdk.utils.SPUtil;

import android.util.Log;

import java.util.HashMap;
import java.util.Map;

import io.flutter.plugin.common.MethodChannel;

// MARK: - Queries
public class YcProductPluginQuery {

    private static final String TAG = "YcProductPlugin";

    /// Query the basic information
    public static void queryDeviceBasicInfo(Object arguments, @NonNull MethodChannel.Result result) {

        YCBTClient.getDeviceInfo(new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {
                HashMap map = new HashMap();
                HashMap data = new HashMap();
                try {
                    int state = YcProductPlugin.convertPluginState(i);

                    if (i == 0 && hashMap != null) {
                        HashMap obj = asHashMap(hashMap.get("data"));
                        if (obj != null) {
                            data.put("deviceID", asInt(obj.get("deviceId")));
                            data.put("deviceType", asInt(obj.get("hardwareType")));
                            data.put("batteryStatus", asInt(obj.get("deviceBatteryState")));
                            data.put("batteryPower", asInt(obj.get("deviceBatteryValue")));
                            data.put("firmwareMajorVersion", asInt(obj.get("deviceMainVersion")));
                            data.put("firmwareSubVersion", asInt(obj.get("deviceSubVersion")));
                        } else {
                            Object rawData = hashMap.get("data");
                            if (rawData != null) {
                                Log.w(
                                    TAG,
                                    "getDeviceInfo returned unexpected data type: "
                                        + rawData.getClass().getSimpleName()
                                );
                            }
                        }
                    }

                    map.put("code", state);
                    map.put("data", data);
                    result.success(map);
                } catch (Throwable error) {
                    Log.e(TAG, "queryDeviceBasicInfo callback failed", error);
                    map.put("code", YcProductPluginFlutterType.PluginState.failed);
                    map.put("data", data);
                    result.success(map);
                }
            }
        });
    }

    private static HashMap asHashMap(Object raw) {
        if (raw instanceof HashMap) {
            return (HashMap) raw;
        }
        if (raw instanceof Map) {
            return new HashMap((Map) raw);
        }
        return null;
    }

    private static int asInt(Object raw) {
        if (raw instanceof Integer) {
            return (Integer) raw;
        }
        if (raw instanceof Number) {
            return ((Number) raw).intValue();
        }
        return 0;
    }

    /// Query the MAC address
    public static void queryDeviceMacAddress(Object arguments, @NonNull MethodChannel.Result result) {

        String macAddress = YCBTClient.getBindDeviceMac();

        int state = 0;

        if (macAddress.isEmpty()) {
            state = YcProductPluginFlutterType.PluginState.failed;
        }

        HashMap map = new HashMap();
        map.put("code", state);
        map.put("data", macAddress);
        result.success(map);
    }

    /// Query the device model
    public static void queryDeviceModel(Object arguments, @NonNull MethodChannel.Result result) {

        YCBTClient.getDeviceName(new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {

                int state = YcProductPlugin.convertPluginState(i);

                String deviceName = "";
                if (i == 0 && hashMap != null) {
                    deviceName = (String) hashMap.get("data");
                }

                HashMap map = new HashMap();
                map.put("code", state);
                map.put("data", deviceName);
                result.success(map);
            }
        });
    }

    /// Query the device's main chip platform
    public static void queryDeviceMCU(Object arguments, @NonNull MethodChannel.Result result) {

        YCBTClient.getChipScheme(new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {

                int state = YcProductPlugin.convertPluginState(i);

                int chipScheme = 0;

                if (i == 0 && hashMap != null) {
                    chipScheme = (int) hashMap.get("chipScheme");
                }

                // For older devices
                if (state == YcProductPluginFlutterType.PluginState.unavailable) {
                    state = YcProductPluginFlutterType.PluginState.succeed;
                    chipScheme = 0;
                }

                HashMap map = new HashMap();
                map.put("code", state);
                map.put("data", chipScheme);
                result.success(map);
            }
        });
    }

    /**
     * Get the feature list
     *
     * @param arguments
     * @param result
     */
    public static void getDeviceFeature(Object arguments, @NonNull MethodChannel.Result result) {

        try {

            if (YCBTClient.connectState() != Constants.BLEState.ReadWriteOK) {

                HashMap map = new HashMap();
                map.put("code", YcProductPluginFlutterType.PluginState.failed);
                map.put("data", map);
                result.success(map);

                return;
            }


            HashMap deviceFeature = new HashMap();

            /// Blood pressure
            deviceFeature.put("isSupportBloodPressure", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOOD));

            /// Language setting
            deviceFeature.put("isSupportLanguageSettings", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMANYLANGUAGE));

            /// Message push (master switch)
            deviceFeature.put("isSupportInformationPush", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINFORMATION));

            /// Heart rate
            deviceFeature.put("isSupportHeartRate", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASHEARTRATE));

            /// OTA upgrade
            deviceFeature.put("isSupportOta", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFIRMWAREUPDATE));

            /// Real-time data upload
            deviceFeature.put("isSupportRealTimeDataUpload", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASREALDATA));

            /// Sleep
            deviceFeature.put("isSupportSleep", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSLEEP));

            /// Steps
            deviceFeature.put("isSupportStep", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSTEPCOUNT));

            // MARK: - === Main features 2 ===

            /// Multiple sports
            deviceFeature.put("isSupportSport", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMORESPORT));

            /// HRV
            deviceFeature.put("isSupportHRV", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASHRV));

            /// Respiratory rate
            deviceFeature.put("isSupportRespirationRate", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASRESPIRATORYRATE));

            /// Blood oxygen
            deviceFeature.put("isSupportBloodOxygen", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODOXYGEN));

            /// ECG history
            deviceFeature.put("isSupportHistoricalECG", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASECGHISTORYUPLOAD));

            /// Real-time ECG
            deviceFeature.put("isSupportRealTimeECG", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASECGREALUPLOAD));

            /// Blood pressure alert
            deviceFeature.put("isSupportBloodPressureAlarm", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODALARM));

            /// Heart rate alert
            deviceFeature.put("isSupportHeartRateAlarm", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASHEARTALARM));


            // MARK: - === Alarm types ====

            /// Number of alarms (alarmClockCount 0 means alarms are not supported)
            int alarmClockCount = YCBTClient.getAlarmCount();
            deviceFeature.put("isSupportAlarm", alarmClockCount > 0);

            /// Alarm type: wake up
            deviceFeature.put("isSupportAlarmTypeWakeUp", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASGETUP));

            /// Alarm type: wake up
            deviceFeature.put("isSupportAlarmTypeSleep", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTAKESLEEP));

            /// Alarm type: exercise
            deviceFeature.put("isSupportAlarmTypeExercise", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTAKEEXERCISE));

            /// Alarm type: take medicine
            deviceFeature.put("isSupportAlarmTypeMedicine", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTAKEPILLS));

            /// Alarm type: appointment
            deviceFeature.put("isSupportAlarmTypeAppointment", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASAPPOINT));

            /// Alarm type: party
            deviceFeature.put("isSupportAlarmTypeParty", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASPARTY));

            /// Alarm type: meeting
            deviceFeature.put("isSupportAlarmTypeMeeting", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMEETING));

            /// Alarm type: custom
            deviceFeature.put("isSupportAlarmTypeCustom", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASCUSTOM));


            // MARK: - === Message push ===

            // Group 1
            deviceFeature.put("isSupportInformationTypeTwitter", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTWITTER));
            deviceFeature.put("isSupportInformationTypeFacebook", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFACEBOOK));
            deviceFeature.put("isSupportInformationTypeWeiBo", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSINA));
            deviceFeature.put("isSupportInformationTypeQQ", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASQQ));
            deviceFeature.put("isSupportInformationTypeWeChat", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASWECHAT));
            deviceFeature.put("isSupportInformationTypeEmail", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASEMAIL));
            deviceFeature.put("isSupportInformationTypeSMS", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMESSAGE));
            deviceFeature.put("isSupportInformationTypeCall", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASCALLPHONE));

            // Group 2
            deviceFeature.put("isSupportInformationTypeTelegram", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASOTHERMESSENGER));
            deviceFeature.put("isSupportInformationTypeSkype", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSKYPE));
            deviceFeature.put("isSupportInformationTypeSnapchat", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSNAPCHAT));
            deviceFeature.put("isSupportInformationTypeLine", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASLINE));
            deviceFeature.put("isSupportInformationTypeLinkedIn", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASLINKEDIN));
            deviceFeature.put("isSupportInformationTypeInstagram", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINSTAGRAM));
            deviceFeature.put("isSupportInformationTypeMessenger", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMESSENGER));
            deviceFeature.put("isSupportInformationTypeWhatsApp", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASWHATSAPP));

            // MARK: - === Other features 1 ===

            /// Turn the wrist to wake the screen
            deviceFeature.put("isSupportWristBrightScreen", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASLIFTBRIGHT));

            /// Do not disturb
            deviceFeature.put("isSupportDoNotDisturbMode", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASNOTITOGGLE));

            /// Blood pressure level setting
            deviceFeature.put("isSupportBloodPressureLevelSetting", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODLEVEL));

            /// Factory settings
            deviceFeature.put("isSupportFactorySettings", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFACTORYSETTING));

            /// Find the device
            deviceFeature.put("isSupportFindDevice", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFINDDEVICE));

            /// Find the phone
            deviceFeature.put("isSupportFindPhone", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFINDPHONE));

            /// Anti-loss reminder
            deviceFeature.put("isSupportAntiLostReminder", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASANTILOST));

            /// Sedentary reminder
            deviceFeature.put("isSupportSedentaryReminder", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASLONGSITTING));

            // MARK: - === Other features 2 ===

            /// Encrypted data upload
            deviceFeature.put("isSupportUploadDataEncryption", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASENCRYPTION));

            /// Calls
            deviceFeature.put("isSupportCall", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASPHONESUPPORT));

            /// ECG diagnosis
            deviceFeature.put("isSupportECGDiagnosis", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASECGDIAGNOSIS));

            /// Tomorrow's weather
            deviceFeature.put("isSupportTomorrowWeather", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTOMORROWWEATHER));

            /// Today's weather
            deviceFeature.put("isSupportTodayWeather", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTODAYWEATHER));

            /// Search nearby
            deviceFeature.put("isSupportSearchAround", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSEARCHAROUND));

            /// WeChat Sport
            deviceFeature.put("isSupportWeChatSports", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASWECHATSPORT));

            /// Skin color setting
            deviceFeature.put("isSupportSkinColorSettings", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSKINCOLOR));


            // MARK: - === Other features 3 ===

            /// Temperature
            deviceFeature.put("isSupportTemperature", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTEMP));

            /// Stress
            deviceFeature.put("isSupportPressure", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_PRESSURE));

            /// Maximal oxygen uptake (VO2 max)
            deviceFeature.put("isSupportVo2max", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_MAXIMAL_OXYGEN_INTAKE));

            /// Music control
            deviceFeature.put("isSupportMusicControl", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMUSIC));

            /// Theme
            deviceFeature.put("isSupportTheme", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTHEME));

            /// Electrode position
            deviceFeature.put("isSupportElectrodePosition", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASECGRIGHTELECTRODE));

            /// Blood pressure calibration
            deviceFeature.put("isSupportBloodPressureCalibration", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODPRESSURECALIBRATION));

            /// CVRR
            deviceFeature.put("isSupportCVRR", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASCVRR));

            /// Armpit temperature measurement
            deviceFeature.put("isSupportAxillaryTemperatureMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTEMPAXILLARYTEST));

            /// Temperature warning
            deviceFeature.put("isSupportTemperatureAlarm", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTEMPALARM));

            // MARK: - === Other features 4 ===

            /// Temperature calibration
            deviceFeature.put("isSupportTemperatureCalibration", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTEMPCALIBRATION));

            /// Edit the owner's information
            deviceFeature.put("isSupportHostInfomationEdit", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSETINFO));

            /// Take a photo by hand
            deviceFeature.put("isSupportManualPhotographing", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMANUALTAKEPHOTO));

            /// Shake to take a photo
            deviceFeature.put("isSupportShakePhotographing", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSHAKETAKEPHOTO));

            /// Menstrual cycle
            deviceFeature.put("isSupportFemalePhysiologicalCycle", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFEMALEPHYSIOLOGICALCYCLE));

            /// Watch faces
            deviceFeature.put("isSupportWatchFace", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASDIAL));

            /// Contacts
            deviceFeature.put("isSupportAddressBook", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASCONTACTS));

            /// Precise ECG result
            deviceFeature.put("isECGResultsAccurate", !YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINACCURATEECG));


            // MARK: - Sport modes

            /// Mountain climbing
            deviceFeature.put("isSupportMountaineering", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASMOUNTAINCLIMBING));

            /// Football
            deviceFeature.put("isSupportFootball", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFOOTBALL));

            /// Table tennis
            deviceFeature.put("isSupportPingPang", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASPINGPONG));

            /// Outdoor running
            deviceFeature.put("isSupportOutdoorRunning", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASOUTDOORRUNING));

            /// Indoor running
            deviceFeature.put("isSupportIndoorRunning", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINDOORRUNING));

            /// Outdoor walking
            deviceFeature.put("isSupportOutdoorWalking", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASOUTDOORWALKING));

            /// Indoor walking
            deviceFeature.put("isSupportIndoorWalking", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINDOORWALKING));

            /// Real-time monitoring mode
            deviceFeature.put("isSupportRealTimeMonitoring", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASREALTIMEMONITORINGMODE));

            /// Badminton
            deviceFeature.put("isSupportBadminton", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBADMINTON));

            /// Brisk walking
            deviceFeature.put("isSupportWalk", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASWALKING));

            /// Swimming
            deviceFeature.put("isSupportSwimming", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSWIMMING));

            /// Basketball
            deviceFeature.put("isSupportPlayBall", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBASKETBALL));

            /// Rope skipping
            deviceFeature.put("isSupportRopeSkipping", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASROPESKIPPING));

            /// Cycling
            deviceFeature.put("isSupportRiding", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASRIDING));

            /// Fitness
            deviceFeature.put("isSupportFitness", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASFITNESS));

            /// Running
            deviceFeature.put("isSupportRun", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASRUNNING));

            /// Indoor cycling
            deviceFeature.put("isSupportIndoorRiding", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINDOORRIDING));

            /// Stepper
            deviceFeature.put("isSupportStepper", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSTEPPER));

            /// Rowing machine
            deviceFeature.put("isSupportRowingMachine", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASROWINGMACHINE));

            /// Sit-ups
            deviceFeature.put("isSupportSitUps", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSITUPS));

            /// Jumping
            deviceFeature.put("isSupportJumping", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASJUMPING));

            /// Weight training
            deviceFeature.put("isSupportWeightTraining", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASWEIGHTTRAINING));

            /// Yoga
            deviceFeature.put("isSupportYoga", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASYOGA));

            /// Hiking
            deviceFeature.put("isSupportOnFoot", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASONFOOT));

            // MARK: - === Additional features

            /// Sync real-time sport data
            deviceFeature.put("isSupportSyncRealSportData", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASREALEXERCISEDATA));

            /// Start a heart rate measurement
            deviceFeature.put("isSupportStartHeartRateMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHATESTHEART));

            /// Start a blood pressure measurement
            deviceFeature.put("isSupportStartBloodPressureMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTESTBLOOD));

            /// Start a blood oxygen measurement
            deviceFeature.put("isSupportStartBloodOxygenMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTESTSPO2));

            /// Start a body temperature measurement
            deviceFeature.put("isSupportStartBodyTemperatureMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTESTTEMP));

            /// Start a stress measurement
            deviceFeature.put("isSupportStartPressureMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_PRESSURE_MEASUREMENT));

            /// Start a respiratory rate measurement
            deviceFeature.put("isSupportStartRespirationRateMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTESTRESPIRATIONRATE));

            /// Start a blood glucose measurement
            deviceFeature.put("isSupportStartBloodGlucoseMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_BLOODSUGAR_MEASUREMENT));

            /// Start an HRV measurement
            deviceFeature.put("isSupportStartHRVMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_HRV_MEASUREMENT));

            // Push several types of message
//        public static final String ISHASKINDSINFORMATIONPUSH = "isHasKindsInformationPush";

            /// Custom watch face
            deviceFeature.put("isSupportCustomWatchface", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASCUSTOMDIAL));

            // =========

            /// Precise blood pressure measurement
            deviceFeature.put("isSupportAccurateBloodPressureMeasurement", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASINFLATED));

            /// SOS switch
            deviceFeature.put("isSupportSOS", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSOS));

            /// Blood oxygen alarm
            deviceFeature.put("isSupportBloodOxygenAlarm", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODOXYGENALARM));

            /// Upload precise blood pressure data in real time
            deviceFeature.put("isSupportAccurateBloodPressureRealTimeDataUpload", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASUPLOADINFLATEBLOOD));

            /// Viber message push
            deviceFeature.put("isSupportInformationTypeViber", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASVIBERNOTIFY));

            /// Other message push
            deviceFeature.put("isSupportInformationTypeOther", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASOTHRENOTIFY));

            /// Swap the colors of a custom watch face
            deviceFeature.put("isFlipCustomDialColor", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISFLIPDIALIMAGE));

            /// Five levels of watch brightness
            deviceFeature.put("isSupportFiveSpeedBrightness", YCBTClient.isSupportFunction(Constants.FunctionConstant.WATCHSCREENBRIGHTNESS));


            // =============

            /// Vibration strength setting
            deviceFeature.put("isSupportVibrationIntensitySetting", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASVIBRATIONINTENSITY));

            /// Screen-on time setting
            deviceFeature.put("isSupportScreenTimeSetting", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASSETSCREENTIME));

            /// Screen brightness setting
            deviceFeature.put("isSupportScreenBrightnessAdjust", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASWATCHSCREENBRIGHTNESS));

            /// Blood glucose measurement
            deviceFeature.put("isSupportBloodGlucose", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODSUGAR));

            /// Pause a sport
            deviceFeature.put("isSupportSportPause", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASPAUSEEXERCISE));

            /// Whether a delay is supported when a sport disconnects
            deviceFeature.put("isSupportMotionDelayDisconnect", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_MOTION_DELAY_DISCONNECT));

            /// Reminder to drink water
            deviceFeature.put("isSupportDrinkWaterReminder", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASDRINKWATERREMINDER));

            /// Send a business card
            deviceFeature.put("isSupportBusinessCard", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBUSINESSCARD));

            /// Uric acid measurement
            deviceFeature.put("isSupportUricAcid", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASURICACIDMEASUREMENT));


            // MARK: - Sport modes 4

            /// Tennis
            deviceFeature.put("isSupportVolleyball", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASVOLLEYBALL));

            /// Kayaking
            deviceFeature.put("isSupportKayak", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASKAYAK));

            /// Roller skating
            deviceFeature.put("isSupportRollerSkating", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASROLLERSKATING));

            /// Tennis
            deviceFeature.put("isSupportTennis", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTENNIS));

            /// Golf
            deviceFeature.put("isSupportGolf", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASGOLF));

            /// Elliptical trainer
            deviceFeature.put("isSupportEllipticalMachine", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASELLIPTICALMACHINE));

            /// Dancing
            deviceFeature.put("isSupportDance", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASDANCE));

            /// Rock climbing
            deviceFeature.put("isSupportRockClimbing", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASROCKCLIMBING));


            /// Aerobics
            deviceFeature.put("isSupportAerobics", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASAEROBICS));

            /// Other sports
            deviceFeature.put("isSupportOtherSports", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASOTHERSPORTS));

            /// Blood ketone measurement
            deviceFeature.put("isSupportBloodKetone", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASBLOODKETONEMEASUREMENT));

            /// Supports Alipay
            deviceFeature.put("isSupportAliPay", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASALIIOT));

            /// Android bonding
            deviceFeature.put("isSupportAndroidBind", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASCREATEBOND));

            /// Respiratory rate alert
            deviceFeature.put("isSupportRespirationRateAlarm", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASRESPIRATORYRATEALARM));

            /// Blood lipid measurement
            deviceFeature.put("isSupportBloodFat", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASIMPRECISEBLOODFAT));

            /// Separate monitoring times (E200 measurement)
            deviceFeature.put("isSupportIndependentMonitoringTime", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_INDEPENDENT_AUTOMATIC_TIME_MEASUREMENT));

            /// Upload of local recordings
            deviceFeature.put("isSupportLocalRecordingFileUpload", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_RECORDING_FILE));

            /// Physiotherapy records
            deviceFeature.put("isSupportPhysiotherapyRecords", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_PHYSIOTHERAPY));

            /// Whether Zoom message push is supported
            deviceFeature.put("isSupportInformationTypeZoom", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASZOOMNOTIFY));

            /// Whether TikTok message push is supported
            deviceFeature.put("isSupportInformationTypeTikTok", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASTIKTOKNOTIFY));

            /// Whether KakaoTalk message push is supported
            deviceFeature.put("isSupportInformationTypeKaKaoTalk", YCBTClient.isSupportFunction(Constants.FunctionConstant.ISHASKAKAOTALKNOTIFY));


            // MARK: -

            /// Whether sleep reminders are supported
            deviceFeature.put("isSupportSleepReminder", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_SLEEP_REMIND));

            /// Whether device specification settings are supported
            deviceFeature.put("isSupportDeviceSpecificationsSetting", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_DEVICE_SPEC));

            /// Whether uploading sports recorded on the device is supported
            deviceFeature.put("isSupportLocalSportDataUpload", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_LOCAL_SPORT_DATA));

            /// Whether naps are supported
            deviceFeature.put("isSupportFewSleep", YCBTClient.isSupportFunction(Constants.FunctionConstant.IS_HAS_Sporadic_Naps));

            HashMap map = new HashMap();
            map.put("code", YcProductPluginFlutterType.PluginState.succeed);
            map.put("data", deviceFeature);
            result.success(map);
        } catch (java.lang.Exception e) {
            result.error("GET_DEVICE_FEATURE_ERROR", e.getMessage(), null);
        }

    }
}
