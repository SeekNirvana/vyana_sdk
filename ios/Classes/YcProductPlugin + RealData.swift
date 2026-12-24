//
//  YcProductPlugin + RealData.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/17.
//

import Flutter
import UIKit
import YCProductSDK

// MARK: - Device control
extension YcProductPlugin {
    
    
    /// Set the device listeners
    public func setupDeviceRealDataObserver() {
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(receiveRealTimeData(_ :)),
            name: YCProduct.receivedRealTimeNotification,
            object: nil
        )
        
    }
    
    /// Real-time data received
    @objc private func receiveRealTimeData( _ notification: Notification
    ) {
        
        guard let info = notification.userInfo as? [String: Any] else {
            return
        }
        
        // Real-time heart rate
        if let response = info[YCReceivedRealTimeDataType.heartRate.toString]
            as? YCReceivedDeviceReportInfo,
           //                       let device = response.device,
           let heartRate = response.data as? UInt8,
           heartRate > 0 {
            
            eventSink?(
                [NativeEventType.deviceRealHeartRate: heartRate]
            )
        }
        
        // Blood pressure
        else if let response =
                    info[YCReceivedRealTimeDataType.bloodPressure.toString] as?
                    YCReceivedDeviceReportInfo,
                //           let device = response.device,
                let bloodPressureInfo = response.data as?
                    YCReceivedRealTimeBloodPressureInfo ,
                bloodPressureInfo.heartRate >= 0,
                bloodPressureInfo.systolicBloodPressure >= 0,
                bloodPressureInfo.diastolicBloodPressure >= 0,
                bloodPressureInfo.systolicBloodPressure >=
                    bloodPressureInfo.diastolicBloodPressure {
            
            let info = [
                "heartRate": bloodPressureInfo.heartRate,
                "systolicBloodPressure": bloodPressureInfo.systolicBloodPressure,
                "diastolicBloodPressure":
                    bloodPressureInfo.diastolicBloodPressure,
            ]
            
            var event: [String: Any] = [
                NativeEventType.deviceRealBloodPressure: info
            ]
            // Blood pressure and HRV in one event: returning after HRV used to
            // drop the blood pressure (Vyana item 144).
            if bloodPressureInfo.hrv > 0,
               bloodPressureInfo.hrv <= 150 {
                event[NativeEventType.deviceRealHRV] = "\(bloodPressureInfo.hrv)"
            }
            
            eventSink?(event)
        }
        
        
        // Blood oxygen
        else if let response = info[YCReceivedRealTimeDataType.bloodOxygen.toString]
                    as? YCReceivedDeviceReportInfo,
                //                    let device = response.device,
                let bloodOxygen = response.data as? UInt8,
                bloodOxygen > 0 {
            
            eventSink?([NativeEventType.deviceRealBloodOxygen: bloodOxygen])
        }
        
        // Temperature
        else if let response = info[YCReceivedRealTimeDataType.comprehensiveData.toString] as? YCReceivedDeviceReportInfo,
                let info = response.data as? YCReceivedComprehensiveDataModeInfo  {
            
            let temperature = "\(info.temperature)"
            
            let bloodGlucose = "\(info.bloodGlucose)"
            if( !bloodGlucose.isEmpty && info.bloodGlucose != 0 && info.bloodGlucose != 0x0F){
                eventSink?([NativeEventType.deviceRealBloodGlucose: bloodGlucose])
                return
            }
            
            guard let temperatureString = String(format: "%.1f", temperature).components(separatedBy: ".").last,
                  let temperatureDecimal = Int(temperatureString),
                  temperatureDecimal != 0x0F else {
                
                return
            }
            
            eventSink?([NativeEventType.deviceRealTemperature: temperature])
        }

        // Stress
        else if let response = info[YCReceivedRealTimeDataType.bodyIndexData.toString] as? YCReceivedDeviceReportInfo,
                let info = response.data as? YCReceivedBodyIndexInfo,
                let pressure: Double? = info.pressureIndex,
                pressure ?? 0>0{
           
                eventSink?([NativeEventType.deviceRealPressure: pressure])
           
        }
        
        // Real-time steps
        else if let response = notification.userInfo as? [String: Any],
                let info = response[YCReceivedRealTimeDataType.step.toString] as?
                    YCReceivedDeviceReportInfo,
                //           let device = response.device,
                let sportInfo = info.data as? YCReceivedRealTimeStepInfo {
            
            let distance = sportInfo.distance
            let step = sportInfo.step
            let calories = sportInfo.calories
            
            eventSink?(
                [
                    NativeEventType.deviceRealStep: [
                        "distance": distance,
                        "step": step,
                        "calories": calories
                    ]
                ]
            )
        }
        
        /// Real-time sport state
        else if let response =
                    info[YCReceivedRealTimeDataType.realTimeMonitoringMode.toString] as?
                    YCReceivedDeviceReportInfo,
                //              let device = response.device,
                let data = response.data as? YCReceivedMonitoringModeInfo {
            
            
            let sportTime = data.startTimeStamp
            let sportHearRate = data.heartRate
            let sportStep = Int(data.modeStep)
            let sportCalories = Int(data.modeCalories)
            let sportDistance = Int(data.modeDistance)

            let ppi = Int(data.ppi)
            let vo2max = Int(data.vo2max)

            // if(sportTime == 0 && vo2max != 0){
            //     eventSink?(
            //     [
            //         NativeEventType.deviceRealVo2max: [
            //             "vo2max": vo2max
            //         ]
            //     ]
            // )
            // return
            // }
            
            eventSink?(
                [
                    NativeEventType.deviceRealSport: [
                        "time": sportTime,
                        "heartRate": sportHearRate,
                        "distance": sportDistance,
                        "step": sportStep,
                        "calories": sportCalories,
                        "ppi": ppi,
                        "vo2max": vo2max
                    ]
                ]
            )
        }
        
        // Real-time PPG
        else if let response =
                    info[YCReceivedRealTimeDataType.ppg.toString] as?
                    YCReceivedDeviceReportInfo,
                //              let device = response.device,
                let ppgData = response.data as? [Int32] {
            
            //            print("++== ECG data: \(ppgData)")
            eventSink?([NativeEventType.deviceRealPPGData: ppgData])
        }
        
        // Real-time ECG
        else if let response =
                    info[YCReceivedRealTimeDataType.ecg.toString] as?
                    YCReceivedDeviceReportInfo,
                //              let device = response.device,
                let ecgDatas = response.data as? [Int32] {
            
            // Filter the data
            let mvDatas = parseECGdata(ecgDatas)
            
            eventSink?(
                [
                    NativeEventType.deviceRealECGData: ecgDatas,
                    NativeEventType.deviceRealECGFilteredData: mvDatas
                ]
            )
        }
         // Real-time ACC
        else if let response =
                    info[YCReceivedRealTimeDataType.nAxisSensor.toString] as?
                    YCReceivedDeviceReportInfo,
                //              let device = response.device,
                let accDatas = response.data as? [Int32] {
            
            // Filter the data
            let mvDatas = parseRealACCData(accDatas)
            // 0 means three axes; only three axes exist for now
            let data: [String: Any] = ["data" : mvDatas,"type" : 0]
            eventSink?(
                [
                    NativeEventType.deviceRealACCData: data,
                    NativeEventType.deviceRealACCFilteredData: data
                ]
            )
        }
        // Multi-channel PPG
        else if let response =
                    info[YCReceivedRealTimeDataType.multiChannelPPG.toString] as?
                    YCReceivedDeviceReportInfo,
                //              let device = response.device,
                let multiChannelPPGData = response.data as? YCReceivedMultiChannelPPGInfo {
            
            let data: [String: Any] = [
                       "data": multiChannelPPGData.compositeData,
                       "green": multiChannelPPGData.greenData,
                       "ir": multiChannelPPGData.irData,
                       "red": multiChannelPPGData.redData,
                       "sampleType":multiChannelPPGData.compositeType.rawValue
                   ]
            eventSink?([NativeEventType.deviceMultiChannelPPGData: data])
        }
    }
    /// Process the ACC data
    private func parseRealACCData(_ datas: [Int32]) -> [[String: Float]] {
        var result = [[String: Float]]()
        
        // Parse every 3 elements as one (x, y, z)
        for i in stride(from: 0, to: datas.count, by: 3) {
            guard i + 2 < datas.count else { break }
            
            let x = Float(datas[i])
            let y = Float(datas[i + 1])
            let z = Float(datas[i + 2])
            
            // Convert to a dictionary and add it to the results
            result.append(["x": x, "y": y, "z": z])
        }
        return result
//    }
        // Convert [Int32] to a UInt8 array (byte by byte)
//        let byteData = datas.withUnsafeBytes { Data($0) }.map { $0 }
//        
//        // At least the type byte is needed
//        guard byteData.count >= 1 else {
//            return .threeAxes([]) // Too little data: return empty three-axis data (change this if needed)
//        }
//        
//        // First byte: the data type (00 = three axes, 01 = six axes, 02 = nine axes)
//        let dataType = byteData[0]
//        
//        // The data type gives the number of axes in each sample
//        let axesCount: Int
//        switch dataType {
//        case 0x00:
//            axesCount = 3  // Three axes: 3 values per sample
//        case 0x01:
//            axesCount = 6  // Six axes: 6 values per sample
//        case 0x02:
//            axesCount = 9  // Nine axes: 9 values per sample
//        default:
//            return .threeAxes([]) // Unknown type: return empty data
//        }
//        
//        // Bytes in each sample (2 per axis)
//        let bytesPerSample = axesCount * 2
//        var offset = 1  // The samples start at the second byte
//        var rawValues = [Float]()  // Holds all the axis values
//        
//        // Parse every complete sample
//        while offset + bytesPerSample <= byteData.count {
//            // Parse all the axis values of this sample
//            for _ in 0..<axesCount {
//                // Each axis value has 2 bytes (low byte first)
//                let lowByte = byteData[offset]
//                let highByte = byteData[offset + 1]
//                
//                // Combine them into a signed 16-bit integer
//                let uint16Value = UInt16(highByte) << 8 | UInt16(lowByte)
//                let int16Value = Int16(bitPattern: uint16Value)
//                
//                // Convert to Float and add it to the raw values
//                rawValues.append(Float(int16Value))
//                
//                // Move to the start of the next axis value
//                offset += 2
//            }
//        }
//        
//        // Group the values into tuples by the number of axes
//        switch axesCount {
//        case 3:
//            var result = [(x: Float, y: Float, z: Float)]()
//            // Every 3 values make one three-axis tuple
//            for i in stride(from: 0, to: rawValues.count, by: 3) {
//                guard i + 2 < rawValues.count else { break }
//                result.append((
//                    x: rawValues[i],
//                    y: rawValues[i+1],
//                    z: rawValues[i+2]
//                ))
//            }
//            return .threeAxes(result)
//            
//        case 6:
//            var result = [(x: Float, y: Float, z: Float, a: Float, b: Float, c: Float)]()
//            // Every 6 values make one six-axis tuple
//            for i in stride(from: 0, to: rawValues.count, by: 6) {
//                guard i + 5 < rawValues.count else { break }
//                result.append((
//                    x: rawValues[i],
//                    y: rawValues[i+1],
//                    z: rawValues[i+2],
//                    a: rawValues[i+3],
//                    b: rawValues[i+4],
//                    c: rawValues[i+5]
//                ))
//            }
//            return .sixAxes(result)
//            
//        case 9:
//            var result = [(x: Float, y: Float, z: Float, a: Float, b: Float, c: Float, d: Float, e: Float, f: Float)]()
//            // Every 9 values make one nine-axis tuple
//            for i in stride(from: 0, to: rawValues.count, by: 9) {
//                guard i + 8 < rawValues.count else { break }
//                result.append((
//                    x: rawValues[i],
//                    y: rawValues[i+1],
//                    z: rawValues[i+2],
//                    a: rawValues[i+3],
//                    b: rawValues[i+4],
//                    c: rawValues[i+5],
//                    d: rawValues[i+6],
//                    e: rawValues[i+7],
//                    f: rawValues[i+8]
//                ))
//            }
//            return .nineAxes(result)
//            
//        default:
//            return .threeAxes([])
//        }
        
    }
    
    /// Parse the ECG data
    /// - Parameter datas: <#datas description#>
    private func parseECGdata(_ datas: [Int32]) -> [Float] {
        
        var mvDatas = [Float]()
        for data in datas {
            
            var ecgValue: Float = 0
            ecgValue = ecgAlgorithmManager.processECGData(Int(data))
            
            if (ecgDataCount % 3 == 0) {
                
                let tmpEcgData =
                (ecgValue + previousData + previousPreviousData) / 3.0
                
                // Convert to mv => / 40 / 1000
                let realValue = tmpEcgData / 40.0 / 1000.0
                
                //                if realValue >= 500 {
                //                    mvDatas.append(500)
                //                } else if realValue <= -500 {
                //                    mvDatas.append(-500)
                //                } else {
                //                    mvDatas.append(realValue)
                //                }
                
                mvDatas.append(realValue)
            }
            
            ecgDataCount += 1
            previousPreviousData = previousData
            previousData = ecgValue
        }
        
        return mvDatas
    }
}
