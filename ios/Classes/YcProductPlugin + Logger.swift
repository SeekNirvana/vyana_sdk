//
//  YcProductPlugin + Init.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/4.
//

import Flutter
import UIKit
import YCProductSDK
import JL_BLEKit
import JLDialUnit
import RTKLEFoundation
import RTKOTASDK
import iOSDFULibrary

// MARK: - Initialization
extension YcProductPlugin {
    
    
    /// Get the log file
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func getLogFilePath(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {

        // Get the log files
        let filePath = YCProductLogManager.shared.logFilePath
        result(["code": PluginState.succeed, "data": filePath])
    }

    /// Get the JieLi device's log file
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func getJLDeviceLogFilePath(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {

        YCProduct.shared.jlAssist.mCmdManager.mDeviceLogs.deviceLogDownload { [weak self] logType, progress, savePath in
            /**
             LogTypeDownloading = 0x00,
             LogTypeFailed = 0x01,
             LogTypeSucceed = 0x02,
             LogTypeNoLog = 0x03
             */
            if logType.rawValue == 0x02 ||
                logType.rawValue == 0x03 {
                if(progress == 1){
                    guard let filePath = savePath else{
                        result(["code": PluginState.failed, "data": ""])
                        return;
                    }
                    result(["code": PluginState.succeed, "data": filePath])
                }
            }else{
                result(["code": PluginState.failed, "data": ""])
            }
                
        }
    }
      
    
    /// Get the device's log file
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func getDeviceLogFilePath(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {
        

        // Get the device's log file
        YCProduct.queryDeviceLog {state,response in
            guard state == YCProductState.succeed,let data = response as? String else {
                print("Log: \(response)")
                result(["code": PluginState.failed, "data": ""])
                return
            }
            result(["code": PluginState.succeed, "data": data])
        }
    }


        /// Clear the log file
        /// - Parameters:
        ///   - arguments: <#arguments description#>
        ///   - result: <#result description#>
        public func clearSDKLog(
            _ arguments: Any?,
            result: @escaping FlutterResult
        ) {
            YCProductLogManager.clear();
            result(["code": PluginState.succeed, "data": ""])
        }
   
}
