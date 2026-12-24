//
//  YcProductPlugin + Device.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/4.
//

import Flutter
import UIKit
import CoreBluetooth
import YCProductSDK
import JL_BLEKit
import JLDialUnit
import RTKLEFoundation
import RTKOTASDK
import iOSDFULibrary

extension YcProductPlugin {
    
    /// Connect a device
    /// - Parameters:
    ///   - arguments: the arguments
    ///   - result: the result of connecting
    public func connectDevice(_ arguments: Any?, result: @escaping FlutterResult) {
        
        guard let uuidString = arguments as? String,
              let device = YCProduct.getDeviceByUUID(uuidString) else {
            result(false)
            return
        }
        
        YCProduct.connectDevice(device) { state, error in
            result(state == .connected)
        }
    }
    
    /// Reconnects to a saved ring by its CoreBluetooth identifier, without a scan.
    /// Answers exactly once: true when that ring is connected, false otherwise.
    /// - Parameters:
    ///   - arguments: the saved identifier (UUID string)
    ///   - result: true or false
    public func reconnectDevice(_ arguments: Any?, result: @escaping FlutterResult) {
        
        // The SDK can report more than one state for one attempt, or none.
        var answered = false
        func answer(_ connected: Bool) {
            DispatchQueue.main.async {
                if answered { return }
                answered = true
                result(connected)
            }
        }
        
        guard let text = arguments as? String,
              let saved = UUID(uuidString: text) else {
            answer(false)
            return
        }
        
        func isConnected() -> Bool {
            guard let current = YCProduct.shared.currentPeripheral else { return false }
            return current.identifier == saved && current.state == .connected
        }
        
        func connect() {
            if isConnected() {
                answer(true)
                return
            }
            // One ring at a time: never take over from another connected ring.
            if YCProduct.shared.currentPeripheral?.state == .connected {
                answer(false)
                return
            }
            guard let device = YCProduct.getDeviceByUUID(saved.uuidString) else {
                answer(false)
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 15) { answer(isConnected()) }
            YCProduct.connectDevice(device) { state, _ in
                if state == .connected {
                    answer(true)
                } else if state != .poweredOn {
                    answer(isConnected())
                }
            }
        }
        
        // Right after the app starts, Bluetooth has not reported its state yet and
        // iOS returns no saved device; give it up to 3 seconds.
        func connectWhenReady(_ triesLeft: Int) {
            if YCProduct.shared.centralManagerState == .unknow && triesLeft > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { connectWhenReady(triesLeft - 1) }
                return
            }
            connect()
        }
        connectWhenReady(12)
    }
    
    /// Disconnected
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func disConnectDevice(_ arguments: Any?, result: @escaping FlutterResult) {
        
        guard let uuidString = arguments as? String else {
            
            result(false)
            return
        }
        
        let device =
        uuidString.isEmpty ?
        YCProduct.shared.currentPeripheral :
        YCProduct.getDeviceByUUID(uuidString)
        
        YCProduct.disconnectDevice(device) { state, error in
            result(state == .disconnected)
        }
    }
    
    /// Scan for devices
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func scanDevice(_ arguments: Any?, result: @escaping FlutterResult) {
        
        // Scan duration
        var delayTime: TimeInterval = 3.0
        if let time = arguments as? Int {
            delayTime = TimeInterval(time)
        }
        

        var items = [[String: Any]]()
        YCProduct.scanningDevice(delayTime: delayTime) { devices, error in
            
            items.removeAll()
            devices.forEach { device in
           
                // Convert them to dictionaries one by one
                var deviceInfo = [String: Any]()
                deviceInfo["name"] = device.name
                deviceInfo["rssiValue"] = device.rssiValue
                deviceInfo["macAddress"] =  device.macAddress
                deviceInfo["deviceIdentifier"] = device.identifier.uuidString
                
                deviceInfo["firmwareVersion"] = device.firmwareVersion
                deviceInfo["deviceSize"] = device.deviceSize
                deviceInfo["deviceColor"] = device.deviceColor
                deviceInfo["imageIndex"] = device.imageIndex
                
                items.append(deviceInfo)
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + delayTime, execute: {
 
            result(items)
        })
    }
    
 
    
    /// Stop scanning for devices
    /// - Parameter result: <#result description#>
    public func stopScanDevice(result: @escaping FlutterResult) {
        YCProduct.stopSearchDevice()
        result(nil)
    }
    
}



// MARK: - Bluetooth state listener
extension YcProductPlugin {
    
    /// Get the Bluetooth state
    /// - Parameter result: <#result description#>
    public func getBluetoothState(result: @escaping FlutterResult) {
    
        let state = YCProduct.shared.centralManagerState
        let bleState = setupBluetoothState(state)
        
        if bleState == BluetoothState.off {
            result(bleState)
            return
        }
        
        if let currentPeripheral = YCProduct.shared.currentPeripheral,
           currentPeripheral.state == .connected {
            result(BluetoothState.connected)
            return
        }
        
        if YCProduct.shared.connectedPeripherals.contains(where: { $0.state == .connected }) {
            result(BluetoothState.connected)
            return
        }
        
        result(bleState)
    }
    
    /// Bluetooth state
    public func setupDeviceStateObserver() {
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(bleDeviceStateChange(_:)),
            name: YCProduct.deviceStateNotification,
            object: nil
        )
    }
    
    /// Bluetooth state
    /// - Parameter notification: <#notification description#>
    @objc private func bleDeviceStateChange(_ notification: Notification) {

        // Wearing state
        // If it contains [YCProduct.ecgElectrodesStateKey], take the state value
        if let info = notification.userInfo as? [String: Any],
           let ecgState = info[YCProduct.ecgElectrodesStateKey] as? YCDeviceRealState,
           let ppgState = info[YCProduct.photoelectricSensorStateKey] as? YCDeviceRealState {
            
    
            var ecgStatusInfo = [String: Any]()
            ecgStatusInfo["EcgStatus"] = ecgState.rawValue
            ecgStatusInfo["PPGStatus"] = ppgState.rawValue
            
            // Return the information that came with it
            eventSink?(
                [
                    NativeEventType.appECGPPGStatus : ecgStatusInfo 
                ]
            )

            return
        } 
          


        
        guard let info = notification.userInfo as? [String: Any],
              let state = info[YCProduct.connecteStateKey] as? YCProductState else {

            return
        }
        
         
        // Map to Flutter's BluetoothState
        let bleState = setupBluetoothState(state)
        
        // If already connected
        if state == YCProductState.connected,
           let device = YCProduct.shared.currentPeripheral {
            
            // Device information
            var deviceInfo = [String: Any]()
            deviceInfo["name"] = device.name
            deviceInfo["rssiValue"] = device.rssiValue
            deviceInfo["macAddress"] =  device.macAddress
            deviceInfo["deviceIdentifier"] = device.identifier.uuidString
            
            // Return the information that came with it
            eventSink?(
                [
                    NativeEventType.deviceInfo: deviceInfo,
                    NativeEventType.bluetoothStateChange: bleState
                ]
            )
             
            return
        }
 
        eventSink?([NativeEventType.bluetoothStateChange: bleState])
    }
    
    
    /// Map the state
    /// - Parameter state: <#state description#>
    /// - Returns: <#description#>
    private func setupBluetoothState(_ state: YCProductState) -> Int {
        
        var bleState = BluetoothState.off
        
        if state == .unauthorized ||
            state == .unknow ||
            state == .unsupported
        {
          
            bleState = BluetoothState.off
            
        } else if state == .poweredOff {
            
            bleState = BluetoothState.off
            
        } else if state == .poweredOn {
            
            bleState = BluetoothState.on
            
        } else if state == .connected {
            
            bleState = BluetoothState.connected
            
        } else if state == .connectedFailed {
            
            bleState = BluetoothState.connectFailed
            
        } else if state == .disconnected {
            
            bleState = BluetoothState.disconnected
            
        } else {
            
            bleState = BluetoothState.on
        }
        
        return bleState
    }
}
