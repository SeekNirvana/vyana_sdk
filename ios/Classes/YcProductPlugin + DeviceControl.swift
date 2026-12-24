//
//  YcProductPlugin + DeviceControl.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/16.
//

import Flutter
import UIKit
import YCProductSDK

// MARK: - Device control
extension YcProductPlugin {
    
    
    /// Set the device listeners
    public func setupDeviceControlObserver() {
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reciveDeviceReportData(_:)),
            name: YCProduct.deviceControlNotification,
            object: nil
        )
        
        // JieLi watch face switched
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(receiveJLWatchFaceChange(_:)),
            name: YCProduct.jlDeviceWachFaceChangeNotification,
            object: nil
        )
    }
    
    /// Receive a watch face change
    /// - Parameter ntf: ntf description
    @objc private func receiveJLWatchFaceChange(_ ntf: Notification) {
        
        guard let info = ntf.object as? [String: Any],
              let name = info[YCProduct.jlDeviceWatcFaceChangeKey] as? String else {
            return
        }
        
        let currentWatchName =
            name.replacingOccurrences(of: "/", with: "")
        
        eventSink?(
            [
                NativeEventType.deviceJieLiWatchFaceChange: currentWatchName
            ]
        )
    }
    
    /// Find-phone received
    @objc private func reciveDeviceReportData(_ notification: Notification) {
        
        guard let info = notification.userInfo as? [String: Any],
              let currentDevice = YCProduct.shared.currentPeripheral else {
            return
        }
        
        // Find the phone
        if  currentDevice.supportItems.isSupportFindPhone,
            let response = info[YCDeviceControlType.findPhone.toString] as?
                YCReceivedDeviceReportInfo,
            let device = response.device,
            currentDevice.identifier.uuidString == device.identifier.uuidString,
            let state = response.data as? YCDeviceControlState {
            
            //
            eventSink?([NativeEventType.deviceControlPhotoStateChange: state.rawValue])
        }
        
        // Photo
        else if (currentDevice.supportItems.isSupportManualPhotographing ||
                 currentDevice.supportItems.isSupportShakePhotographing),
                let response = info[YCDeviceControlType.photo.toString] as?
                    YCReceivedDeviceReportInfo,
                let device = response.device,
                currentDevice.identifier.uuidString == device.identifier.uuidString,
                let state = response.data as? YCDeviceControlPhotoState {
            
            // The device's photo state
            eventSink?([NativeEventType.deviceControlPhotoStateChange: state.rawValue])
            
        }
        
        // One-tap measurement
        else if let result =
                    ((info[YCDeviceControlType.healthDataMeasurementResult.toString]) as?
                     YCReceivedDeviceReportInfo)?.data as?
                    YCDeviceControlMeasureHealthDataResultInfo {
            
            // Measurement state
            let state = result.state.rawValue
            
            // Measurement type
            let healthDataType = result.dataType.rawValue
            
            eventSink?(
                [
                    NativeEventType.deviceHealthDataMeasureStateChange: [
                        "state": state,
                        "healthDataType": healthDataType
                    ]
                ]
            )
            
        }
        
        // Sport state
        else if let info = notification.userInfo as? [String: Any],
                let response = info[YCDeviceControlType.sportModeControl.toString] as?
                    YCReceivedDeviceReportInfo,
                let result = response.data as? YCDeviceControlSportModeControlInfo {
            
            // Sport state
            let state = result.state.rawValue
            
            // Sport type
            let sportType = result.sportType.rawValue
            
            eventSink?(
                [
                    NativeEventType.deviceSportStateChange: [
                        "state": state,
                        "sportType": sportType
                    ],
                ]
            )
        }
        
        // Watch face switched
        else if let info = notification.userInfo as? [String: Any],
                 let dialID = ((info[YCDeviceControlType.switchWatchFace.toString]) as?
                               YCReceivedDeviceReportInfo)?.data as? UInt32 {
            
            // Watch face switched
            eventSink?([
                NativeEventType.deviceWatchFaceChange: dialID]
            )
            
        }
        
        // ECG measurement finished
        else if let info = notification.userInfo as? [String: Any],
                    let _ = info[YCDeviceControlType.stopRealTimeECGMeasurement.toString] as?
                        YCReceivedDeviceReportInfo  {
            // Watch face switched
            eventSink?([
                NativeEventType.deviceEndECG: 0]
            )
        }
        
    }
    
    
    /// The app controls taking photos
    public func appControlTakePhoto(_ arguments: Any?, result: @escaping FlutterResult) {
        
        guard let isEnable = arguments as? Bool else {
            result(["code": PluginState.failed,
                    "data": ""]
            )
            return
        }
        
        YCProduct.takephotoByPhone(isEnable: isEnable) { state, response in
            
            result(["code": self.convertFlutterState(state),
                    "data": ""]
            )
        }
    }
    
    
    /// Control a sport
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func appControlSport(_ arguments: Any?, result: @escaping FlutterResult) {
        
        guard let list = arguments as? [Int],
              let stateValue = list.first,
              let state = YCDeviceSportState(rawValue: UInt8(stateValue)),
              let sportTypeValue = list.last,
              let sportType = YCDeviceSportType(rawValue: UInt8(sportTypeValue))
        else {
            result(["code": PluginState.failed,
                    "data": ""]
            )
            return
        }
        
        
        YCProduct.controlSport(state: state, sportType: sportType) { state, response in
            
            result(["code": self.convertFlutterState(state),
                    "data": ""]
            )
        }
    }
    
    
    /// Control a measurement from the app
    /// - Parameters:
    ///   - call.arguments: <#call.arguments description#>
    ///   - result: <#result description#>
    public func appControlMeasureHealthData(_ arguments: Any?, result: @escaping FlutterResult) {
        
        guard let list = arguments as? [Int],
              let measureTypeValue = list.first,
              let measureType = YCAppControlHealthDataMeasureType(rawValue: UInt8(measureTypeValue)),
              let dataTypeValue = list.last,
              let dataType = YCAppControlMeasureHealthDataType(rawValue: UInt8(dataTypeValue))
        else {
            result(["code": PluginState.failed,
                    "data": ""]
            )
            return
        }
        
        YCProduct.controlMeasureHealthData(
            measureType: measureType,
            dataType: dataType
        ) { state, response in
            
            result(["code": self.convertFlutterState(state),
                    "data": ""]
            )
            
        }
    }
    
    
    /// Real-time data upload
    public func realTimeDataUpload(_ arguments: Any?, result: @escaping FlutterResult) {
        
        guard let list = arguments as? [Any],
              let isEnable = list.first as? Bool,
              let dataTypeValue = list.last as? Int,
              let dataType = YCRealTimeDataType(rawValue: UInt8(truncatingIfNeeded: dataTypeValue))
              
        else {
            result(["code": PluginState.failed,
                    "data": ""]
            )
            return
        }
        
        YCProduct.realTimeDataUplod(isEnable: isEnable, dataType: dataType) { state, response in
            
            result(["code": self.convertFlutterState(state),
                    "data": ""]
            )
        }
    }
}
