//
//  YcProductPlugin + Common.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/4.
//

import Foundation


// MARK: - Types matching the Dart side

/// Types of event sent by the native side
public struct NativeEventType {
    
    /// Device information
    static let deviceInfo = "deviceInfo"
    
    /// The device's Bluetooth state changed
    static let bluetoothStateChange = "bluetoothStateChange"
    
    /// The device's photo state changed
    static let deviceControlPhotoStateChange = "deviceControlPhotoStateChange"
    
    /// The device's find-phone state changed
    static let deviceControlFindPhoneStateChange = "deviceControlFindPhoneStateChange"
    
    /// The device's one-tap measurement state changed
    static let deviceHealthDataMeasureStateChange =
        "deviceHealthDataMeasureStateChange"
    
    /// The device's sport state changed
    static let deviceSportStateChange =
        "deviceSportStateChange"

    /// Watch face switched
    static let deviceWatchFaceChange =
        "deviceWatchFaceChange"
    
    /// JieLi watch face changed
    static let deviceJieLiWatchFaceChange =
        "deviceJieLiWatchFaceChange"
    
    /// JieLi speech recognition state
     static let deviceJLAudioState = "deviceJLAudioState"

     /// JieLi speech recognition finished
     static let deviceJLAudioComplete = "deviceJLAudioComplete"
    
    // MARK: - Real-time data
    
    /// Steps
    static let deviceRealStep = "deviceRealStep"
    
    /// Sport
    static let deviceRealSport = "deviceRealSport"
    
    /// Heart rate
    static let deviceRealHeartRate = "deviceRealHeartRate"
    
    /// Blood pressure
    static let deviceRealBloodPressure = "deviceRealBloodPressure"
    
    /// Blood oxygen
    static let deviceRealBloodOxygen = "deviceRealBloodOxygen"
    
    /// Temperature
    static let deviceRealTemperature = "deviceRealTemperature"

    /// Stress
    static let deviceRealPressure = "deviceRealPressure"

    /// Maximal oxygen uptake (VO2 max)
    static let deviceRealVo2max = "deviceRealVo2max"

    /// Blood glucose
    static let deviceRealBloodGlucose: String = "deviceRealBloodGlucose"

    /// HRV
    static let deviceRealHRV: String = "deviceRealHRV"
    
    /// Real-time ECG data
    static let deviceRealECGData = "deviceRealECGData"
    
    /// Real-time ACC data
    static let deviceRealACCData = "deviceRealACCData"
    
    /// Real-time ECG data, filtered
    static let deviceRealECGFilteredData = "deviceRealECGFilteredData"
    
    /// Real-time ACC data, filtered
    static let deviceRealACCFilteredData = "deviceRealACCFilteredData"

    /// Real-time PPG data
    static let deviceRealPPGData = "deviceRealPPGData"
    
    /// Multi-channel PPG data
    static let deviceMultiChannelPPGData = "deviceMultiChannelPPGData"
    
    /// Real-time RR data
    static let deviceRealECGAlgorithmRR = "deviceRealECGAlgorithmRR"
    
    /// Real-time HRV data
    static let deviceRealECGAlgorithmHRV = "deviceRealECGAlgorithmHRV"
    
    static let deviceEndECG = "deviceEndECG"
    
    static let  appECGPPGStatus = "appECGPPGStatus"
}

/// Bluetooth state
public class BluetoothState {
    static let off = 0                       // Bluetooth off
    static let on = 1                    // Bluetooth on
    static let connected = 2             // Connected
    static let connectFailed = 3         // Connection failed
    static let disconnected = 4          // Disconnected
}

/// Status of the plugin's API
class PluginState {
    static let succeed          = 0    // Succeeded
    static let failed           = 1    // Failed
    static let unavailable      = 2    // Not supported by the device
}

/// Health data types
class HealthDataType {
    static let step = 0                       // Steps (steps, distance, calories)
    static let sleep = 1                      // Sleep
    static let heartRate = 2                  // Heart rate
    static let bloodPressure = 3              // Blood pressure
    static let combinedData = 4               // Combined data (body temperature, blood oxygen, respiratory rate, blood glucose and so on)
    static let invasiveComprehensiveData = 5  // Invasive data (blood lipids and uric acid)
    static let sportHistoryData        = 6    // Sport history
    static let bodyIndexData = 7              // Stress, maximal oxygen uptake (VO2 max)
    static let historyWearData = 8            // Wearing history
}


/// Upgrade state
public enum DeviceUpdateState: Int {
    case start                          // Start the upgrade
    case upgradingResources             // Upgrading the resources
    case upgradeResourcesFinished       // Finished upgrading the resources
    case upgradingFirmware              // Upgrading the firmware
    case succeed                        // Upgrade finished
    case failed                         // Upgrade failed
    
    case installingWatchFace            // Installing the watch face
}
