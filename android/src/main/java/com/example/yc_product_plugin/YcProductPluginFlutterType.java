package com.example.yc_product_plugin;

/**
 * Data types defined on the Flutter side
 */
public class YcProductPluginFlutterType {

    // Format the code: opt + cmd + L

    /// Upgrade state
    class DeviceUpdateState {
        static final int start = 0; // Start
        static final int upgradingResources = 1; // Upgrading the resources
        static final int upgradeResourcesFinished = 2; // Finished upgrading the resources
        static final int upgradingFirmware = 3; // Upgrading the firmware
        static final int succeed = 4;
        static final int failed = 5;

        static final int installingWatchFace = 6;  // Installing the watch face
    }

    /// Status of the plugin's API
    class PluginState {
        static final int succeed          = 0;    // Succeeded
        static final int failed           = 1;    // Failed
        static final int unavailable      = 2;    // Not supported by the device
    }



    /// Types of event sent by the native side
    class NativeEventType {

        // Device information
        static final String deviceInfo = "deviceInfo";

        // Bluetooth state changed
        static final String bluetoothStateChange = "bluetoothStateChange";

        // The device's photo state changed
        static final String deviceControlPhotoStateChange = "deviceControlPhotoStateChange";

        /// The device's find-phone state changed
        static final String deviceControlFindPhoneStateChange = "deviceControlFindPhoneStateChange";

        /// The device's one-tap measurement state changed
        static final String deviceHealthDataMeasureStateChange =
                "deviceHealthDataMeasureStateChange";

        /// The device's sport state changed
        static final String deviceSportStateChange = "deviceSportStateChange";

        /// Watch face changed
        static final String deviceWatchFaceChange = "deviceWatchFaceChange";

        /// JieLi watch face changed
        static final String deviceJieLiWatchFaceChange =
                "deviceJieLiWatchFaceChange";

        // MARK: - Real-time data

        /// Steps
        static final String deviceRealStep = "deviceRealStep";

        /// Sport
        static final String deviceRealSport = "deviceRealSport";

        /// Heart rate
        static final String deviceRealHeartRate = "deviceRealHeartRate";

        /// Blood pressure
        static final String deviceRealBloodPressure = "deviceRealBloodPressure";

        /// Blood oxygen
        static final String deviceRealBloodOxygen = "deviceRealBloodOxygen";

        /// Temperature
        static final String deviceRealTemperature = "deviceRealTemperature";

        /// Stress
        static final String deviceRealPressure = "deviceRealPressure";

        /// Maximal oxygen uptake (VO2 max)
        static final String deviceRealVo2max = "deviceRealVo2max";
   
        /// Blood glucose
        static final String deviceRealBloodGlucose = "deviceRealBloodGlucose";

        /// HRV
        static final String deviceRealHRV = "deviceRealHRV";

        /// Real-time ECG data
        static final String deviceRealECGData = "deviceRealECGData";

        /// Real-time ECG data, filtered
        static final String deviceRealECGFilteredData = "deviceRealECGFilteredData";

        /// Real-time PPG data
        static final String deviceRealPPGData = "deviceRealPPGData";

        /// Real-time RR data
        static final String deviceRealECGAlgorithmRR = "deviceRealECGAlgorithmRR";

        /// Real-time HRV data
        static final String deviceRealECGAlgorithmHRV = "deviceRealECGAlgorithmHRV";

        static final String deviceEndECG = "deviceEndECG";

        static final String appECGPPGStatus = "appECGPPGStatus";

        static final String deviceRealACCData = "deviceRealACCData";

        static final String deviceMultiChannelPPGData = "deviceMultiChannelPPGData";
    }

    /// Bluetooth state
    class BluetoothState {
        static final int off = 0;                   // Bluetooth off
        static final int on = 1;                    // Bluetooth on
        static final int connected = 2;             // Connected
        static final int connectFailed = 3;         // Connection failed
        static final int disconnected = 4;          // Disconnected
    }

    /// Health data types
    class HealthDataType {
        static final int step = 0;                          // Steps (steps, distance, calories)
        static final int sleep = 1;                         // Sleep
        static final int heartRate = 2;                     // Heart rate
        static final int bloodPressure = 3;                 // Blood pressure
        static final int combinedData = 4;                  // Combined data (body temperature, blood oxygen, respiratory rate, blood glucose and so on)
        static final int invasiveComprehensiveData = 5;     // Invasive data (blood lipids and uric acid)
        static final int sportHistoryData        = 6;       // Sport history

        static final int bodyIndexData = 7;                      // Stress, maximal oxygen uptake (VO2 max)

        static final int WearingStatus = 8;
    }
}