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
    
    
    /// Initialize the SDK
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func initSDK(_ arguments: Any?, result: @escaping FlutterResult) {
        
        _ = YCProduct.shared
        
        // Read the arguments
        if let args = arguments as? [Bool],
           let isReconnectEnable = args.first,
           let isLogEnable = args.last {
            
            YCProduct.shared.isReconnectEnable = isReconnectEnable
            
            if isLogEnable {
                YCProduct.setLogLevel(.normal, saveLevel: .normal)
            } else {
                YCProduct.setLogLevel(.off, saveLevel: .off)
            }
        }
        
        result(nil)
    }
    
    
    /// Set whether reconnecting is on
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func setReconnectEnabled(_ arguments: Any?, result: @escaping FlutterResult) {
        
        if let isReconnectEnable = arguments as? Bool {
            YCProduct.shared.isReconnectEnable = isReconnectEnable
        }
        
        result(nil)
    }
    
    /// Clear the queue
    /// - Parameter result: <#result description#>
    public func clearQueue(result: @escaping FlutterResult) {
        YCProduct.shared.clearQueue()
        result(nil)
    }
      
   
}
