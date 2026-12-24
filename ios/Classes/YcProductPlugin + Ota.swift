//
//  YcProductPlugin + Ota.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/20.
//

import UIKit
import Flutter
import YCProductSDK
import iOSDFULibrary
import RTKOTASDK
import JLDialUnit
import JL_BLEKit
import ZIPFoundation

/**
 What an OTA reports
    1. State changes: ready, upgrading, upgraded, ended, error
                        Progress and error information
    2. How JieLi differs
        
 
 */

/// Upgrade file
private var upgradeFilePath: String = ""

// MARK: - NRF

/// Controls the NRF upgrade
private var dfuController: DFUServiceController?

// MARK: - RTK

/// Manages the RTK upgrade
private var rtkDFUUpgrade: RTKDFUUpgrade?

/// Firmware images for the RTK upgrade
private var rtkImages: [RTKOTAUpgradeBin]?


// MARK: - JL

/// Number of repeated scans
private let REPEAT_SCAN_JL_FORCE_OTA_COUNT = 5

/// Number of repeated scans
private var repeatScanJLCount: Int = 0

/// Address to reconnect to
private var reconnectJLMacAddress: String = ""

/// Device list
private var jlForceOtaDevices = [CBPeripheral]()

 


// MARK: - OTA
extension YcProductPlugin {
    
    public func deviceUpgrade(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {
        
        // Read the arguments
        guard let list = arguments as? [Any],
        let mcuValue = list.first as? Int,
        let mcu = YCDeviceMCUType(rawValue: UInt8(mcuValue)),
        let filePath: String = list.last as? String,
        let device = YCProduct.shared.currentPeripheral
        else {
            
            result(["code": PluginState.failed,
                    "data": ""]
            )
            
            return
        }
        
        // Find the matching upgrade firmware
        switch mcu {
        case .rtk8762c, .rtk8762d:
            
            startRTKFirmwareUpgrade(
                filePath,
                device: device
            )
            
            result(nil)
            
        case .nrf52832:
            startNRFFirmwareUpgrade(filePath, device: device)
            result(nil)
            
        case .jl632n, .jl701n:
            startJLFirmwareUpgrade(filePath, device: device)
            result(nil)
            
        default:
            result(nil)
        }
        
    }
    
}

// MARK: - JieLi OTA
extension YcProductPlugin {
    
    /// Firmware upgrade
    /// - Parameters:
    ///   - filePath: the file
    ///   - device: the device
    func startJLFirmwareUpgrade(_ filePath: String,
                                device: CBPeripheral) {
        
        
        upgradeFilePath = filePath
        reconnectJLMacAddress = device.macAddress
        
        jlDeviceOTA(device, filePath: filePath)
        
//        if YCProduct.isJLDeviceForceOTA() ||
//            device.mcu == .jl632n ||
//            device.basicInfo.deviceType == .bodyTemperatureSticker ||
//            device.basicInfo.deviceType == .ecgStickers {
//            jlDeviceOTA(device, filePath: filePath)
//            return
//        }
//
//        // Ordinary JieLi watch
//        YCProduct.openJLDialFileSystem { [weak self] isSuccess in
//
//            self?.jlDeviceOTA(device, filePath: filePath)
//        }
        
    }
    
    /// JieLi OTA
    /// - Parameters:
    ///   - device: <#device description#>
    ///   - filePath: <#filePath description#>
    private func jlDeviceOTA(
        _ device: CBPeripheral,
        filePath: String
    ) {
        
        YCProduct.jlDeviceUpgradeFirmware(device, filePath: filePath) { [weak self] state, progress, didSend in
            
            switch state {
                
            case .start:
                let info = [
                    "code": DeviceUpdateState.start.rawValue,
                    "progress": "0.0",
                    "error": "",
                ] as [String : Any]
                
                YcProductPlugin.methodChannel?.invokeMethod(
                    "upgradeState",
                    arguments: info
                )
                
            case .success:
                let info = [
                    "code": DeviceUpdateState.succeed.rawValue,
                    "progress": "1.0",
                    "error": "",
                ] as [String : Any]
                
                YcProductPlugin.methodChannel?.invokeMethod(
                    "upgradeState",
                    arguments: info
                )
                
            case .failed:
                let info = [
                    "code": DeviceUpdateState.failed.rawValue,
                    "progress": "0.0",
                    "error": "failed",
                ] as [String : Any]
                
                YcProductPlugin.methodChannel?.invokeMethod(
                    "upgradeState",
                    arguments: info
                )
                
            case .uiUpdating:
                let info = [
                    "code": DeviceUpdateState.upgradingResources.rawValue,
                    "progress": String(format: "%.2f", progress),
                    "error": "",
                ] as [String : Any]
                
                YcProductPlugin.methodChannel?.invokeMethod(
                    "upgradeState",
                    arguments: info
                )
                
            case .upgrading:
                let info = [
                    "code": DeviceUpdateState.upgradingFirmware.rawValue,
                    "progress": String(format: "%.2f", progress),
                    "error": "",
                ] as [String : Any]
                
                YcProductPlugin.methodChannel?.invokeMethod(
                    "upgradeState",
                    arguments: info
                )
                
            case .updateUIFinished:
                
                let info = [
                    "code": DeviceUpdateState.upgradeResourcesFinished.rawValue,
                    "progress": String(format: "%.2f", progress),
                    "error": "",
                ] as [String : Any]
                
                YcProductPlugin.methodChannel?.invokeMethod(
                    "upgradeState",
                    arguments: info
                )
                
                self?.reconnectJLDeviceWithMacAddr()
                
            default:
                break
            }
        }
    }
    
    /// Time is up
    @objc private func scanJLForceOtaDevice() {
        
        repeatScanJLCount += 1
        
        if repeatScanJLCount >= REPEAT_SCAN_JL_FORCE_OTA_COUNT {
            
            YCProductLogManager.write(
                message: "Reconnect limit reached, reconnecting failed."
            )
             
            let info = [
                "code": DeviceUpdateState.failed.rawValue,
                "progress": "0.0",
                "error": "reconnected failed",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
            return
        }
        
        YCProductLogManager.write(
            message: "Scanning again for the device to reconnect to: \(repeatScanJLCount)"
        )
        
        
        // Scan for devices
        jlForceOtaDevices.removeAll() // Clear the devices
        YCProduct.scanningDevice(delayTime: 3.0 ) { devices, error in
            
            for device in devices where jlForceOtaDevices.contains(device) == false  {
                jlForceOtaDevices.append(device)
//                if device.name?.hasPrefix("ET310") ?? false {
//                    print("++== \(device.name ?? "" )")
//                }
            }
        }
        
        // Scan finished, prepare to connect
        perform(
            #selector(connectJLForceOtaDevice),
            with: nil,
            afterDelay: 3.5
        )
    }
    
    /// Reconnect to the device for the OTA
    @objc func reconnectJLDeviceWithMacAddr() {
        
        // Wait for the device to restart
        usleep(2500_000)
        
        repeatScanJLCount = 0
        
        YCProductLogManager.write(message: "Got the device state, ready to reconnect. \(repeatScanJLCount)")
        
        scanJLForceOtaDevice()
    }
    
    /// Device again
    @objc private func connectJLForceOtaDevice() {
        
        YCProductLogManager.write(message: "JL OTA scan finished, looking for the device for the second upgrade step.")
 
        // Look for the device
        for device in jlForceOtaDevices {
            
            if device.macAddress.uppercased() == reconnectJLMacAddress.uppercased() {
                
                YCProductLogManager.write(
                    message: "Device found, reconnecting: \(device.name ?? "")"
                )
                
                YCProduct.connectDevice(device) { [weak self] state, error in
                    
                    if state == .connected {
                        
                        YCProductLogManager.write(
                            message: "Reconnected, upgrading the firmware: \(device.name ?? "" )"
                        )
                         
                        
                        self?.startJLFirmwareUpgrade(
                            upgradeFilePath,
                            device: device
                        )
                        
                    } else {
                        
                        YCProductLogManager.write(
                            message: "JL OTA reconnecting failed: \(device.name ?? ""), \(repeatScanJLCount)"
                        )
                        
                        self?.scanJLForceOtaDevice()
                         
                    }
                }
                
                return
            }
        }
        
        // Not found
        YCProductLogManager.write(
            message: "No devices found: \(repeatScanJLCount)"
        )
        
        scanJLForceOtaDevice()
    }
}

// MARK: - RTK upgrade
extension YcProductPlugin: RTKDFUUpgradeDelegate {
    
    
    /// Upgrade an RTK device
    func startRTKFirmwareUpgrade(_ filePath: String, device: CBPeripheral) {
         
        // Initialize
        #if DEBUG
        RTKLog.setLogLevel(.warning)
        #else
        RTKLog.setLogLevel(.off)
        #endif
        
        rtkDFUUpgrade = RTKDFUUpgrade(peripheral: device)
        rtkDFUUpgrade?.delegate = self
        
        // Check the version strictly
        rtkDFUUpgrade?.usingStrictImageCheckMechanism = true
        
        // Check the battery level
        rtkDFUUpgrade?.batteryLevelLimit = RTKDFUBatteryLevel.zero

        
        // Load the file
        guard let zipFile = try? RTKOTAUpgradeBin.imagesExtracted(fromMPPackFilePath: filePath),
           zipFile.count == 1,
              zipFile.last?.icDetermined == false else {
        
            debugPrint(" === OA cannot upgrade, loading the file failed ")
            
            let info = [
                "code": DeviceUpdateState.failed.rawValue,
                "progress": "0.0",
                "error": "load file failed",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
            return
        }
        
        rtkImages = zipFile
        
        // Start the upgrade
        // We use the silent upgrade, so nothing to set here
//        (rtkDFUUpgrade as? RTKDFUUpgradeGATT)?.prefersUpgradeUsingOTAMode = false
        rtkDFUUpgrade?.prepareForUpgrade()
        
    }
    
    
    /// Cannot upgrade (while preparing)
    /// - Parameters:
    ///   - task: <#task description#>
    ///   - error: <#error description#>
    public func dfuUpgrade(_ task: RTKDFUUpgrade, couldNotUpgradeWithError error: Error) {
        
        debugPrint(" === OA cannot upgrade couldNotUpgradeWithError ")
        
        let info = [
            "code": DeviceUpdateState.failed.rawValue,
            "progress": "0.0",
            "error": error.localizedDescription,
        ] as [String : Any]
        
        YcProductPlugin.methodChannel?.invokeMethod(
            "upgradeState",
            arguments: info
        )
    }
    
    /// Ready to upgrade
    public func dfuUpgradeDidReady(for task: RTKDFUUpgrade) {
        
        guard let deviceInfo = task.deviceInfo,
           let upgradeBins = rtkImages else {
             
            debugPrint(" === OA upgrade failed dfuUpgradeDidReady")
            
            let info = [
                "code": DeviceUpdateState.failed.rawValue,
                "progress": "0.0",
                "error": "dfuUpgradeDidReady failed",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
            return
        }
        
        upgradeBins.last?.assertAvailable(forPeripheralInfo: deviceInfo)
        rtkDFUUpgrade?.upgrade(withImages: upgradeBins)
        
        // Ready to upgrade
        debugPrint("=== Tell the user the upgrade is ready dfuUpgradeDidReady ")
        
        let info = [
            "code": DeviceUpdateState.start.rawValue,
            "progress": "0.0",
            "error": "",
        ] as [String : Any]
        
        YcProductPlugin.methodChannel?.invokeMethod(
            "upgradeState",
            arguments: info
        )
    }
    
    /// Upgrading
    public func dfuUpgrade(_ task: RTKDFUUpgrade, withDevice connection: RTKProfileConnection, didSendBytesCount length: UInt, ofImage image: RTKOTAUpgradeBin) {
        
        let progress = task.progress.fractionCompleted
        
//        debugPrint("=== Upgrading didSendBytesCount \(progress)")
        
        let info = [
            "code": DeviceUpdateState.upgradingFirmware.rawValue,
            "progress": String(format: "%.2f", progress),
            "error": "",
        ] as [String : Any]
        
        YcProductPlugin.methodChannel?.invokeMethod(
            "upgradeState",
            arguments: info
        )
        
    }
    
    /// Upgrade finished
    public func dfuUpgrade(_ task: RTKDFUUpgrade, withDevice connection: RTKProfileConnection, didCompleteSendImage image: RTKOTAUpgradeBin) {
        
//        debugPrint("=== Upgrade finished \(task.progress.fractionCompleted)")
         
    }
    
    /// The upgrade ended
    public func dfuUpgrade(_ task: RTKDFUUpgrade, didFinishUpgradeWithError error: Error?
    ) {
     
        if error == nil {
//            debugPrint(" === OA upgrade succeeded didFinishUpgradeWithError === ")
            
            let info = [
                "code": DeviceUpdateState.succeed.rawValue,
                "progress": "1.0",
                "error": "",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
            return
        }
        
//        debugPrint(" === OA upgrade failed didFinishUpgradeWithError ")
        
        let info = [
            "code": DeviceUpdateState.failed.rawValue,
            "progress": "0.0",
            "error": error?.localizedDescription ?? "",
        ] as [String : Any]
        
        YcProductPlugin.methodChannel?.invokeMethod(
            "upgradeState",
            arguments: info
        )
    }
    
    
}

// MARK: - NRF upgrade
extension YcProductPlugin: DFUServiceDelegate, DFUProgressDelegate {
    
    /// Firmware upgrade
    /// - Parameters:
    ///   - filePath: the file
    ///   - device: the device
    func startNRFFirmwareUpgrade(
        _ filePath: String,
        device: CBPeripheral
    ) {
        
        let url = URL(fileURLWithPath: filePath)
        
        guard let dfuFirmware = try? DFUFirmware(urlToZipFile: url) else {
    
            debugPrint(" === OA cannot upgrade, loading the file failed ")
            
            let info = [
                "code": DeviceUpdateState.failed.rawValue,
                "progress": "0.0",
                "error": "load file failed",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
            return
        }
        
        let initiator =
            DFUServiceInitiator(queue: DispatchQueue.main,
                                delegateQueue: DispatchQueue.main,
                                progressQueue: DispatchQueue.main,
                                loggerQueue: DispatchQueue.main
            )
        
        initiator.delegate = self
        initiator.progressDelegate = self
        
        initiator.forceDfu = false
        initiator.alternativeAdvertisingNameEnabled = false
        initiator.enableUnsafeExperimentalButtonlessServiceInSecureDfu = true
        
        _ = initiator.with(firmware: dfuFirmware)
        dfuController = initiator.start(target: device)
    }
    
    // State changed
    public func dfuStateDidChange(to state: DFUState) {
        
//        debugPrint(" === OTA state changed : \(state.rawValue) ")
        
        switch state {
        
        case .disconnecting:
            break
            
        case .connecting:
            break
            
        case .starting:
            break
            
        case .enablingDfuMode:
            break
        
        case .uploading: // DFU
            let info = [
                "code": DeviceUpdateState.start.rawValue,
                "progress": "0.0",
                "error": "",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
        case .validating:
            break
            
        case .completed:
            
            let info = [
                "code": DeviceUpdateState.succeed.rawValue,
                "progress": "1.0",
                "error": "",
            ] as [String : Any]
            
            YcProductPlugin.methodChannel?.invokeMethod(
                "upgradeState",
                arguments: info
            )
            
        case .aborted:
            break
        }
        
    }
    
    // Upgrade error
    public func dfuError(_ error: DFUError, didOccurWithMessage message: String) {
        
//        debugPrint(" === Upgrade error didOccurWithMessage ")
        let info = [
            "code": DeviceUpdateState.failed.rawValue,
            "progress": "0.0",
            "error": "error code: \(error.rawValue)",
        ] as [String : Any]
        
        YcProductPlugin.methodChannel?.invokeMethod(
            "upgradeState",
            arguments: info
        )
    }
    
    // Upgrade progress
    public func dfuProgressDidChange(for part: Int, outOf totalParts: Int, to progress: Int, currentSpeedBytesPerSecond: Double, avgSpeedBytesPerSecond: Double) {
        
//        debugPrint(" === Upgrade progress \(Float(progress) * 0.01)  ")
        
        let upgradeProgress = Float(progress) * 0.01
        
        let info = [
            "code": DeviceUpdateState.upgradingFirmware.rawValue,
            "progress": String(format: "%.2f", upgradeProgress),
            "error": "",
        ] as [String : Any]
        
        YcProductPlugin.methodChannel?.invokeMethod(
            "upgradeState",
            arguments: info
        )
        
    }
}
