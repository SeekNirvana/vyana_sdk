//
//  YcProductPlugin + Contacts.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/12/30.
//

import UIKit
import Flutter
import YCProductSDK


/// Send the contact's index
private var sendContactIndex = 0

/// Contact list
private var contactList = [[String : String]]()


// MARK: - Ordinary contacts
extension YcProductPlugin {
    
    
    /// Send the contacts
    /// - Parameters:
    ///   - arguments: <#arguments description#>
    ///   - result: <#result description#>
    public func updateDeviceContacts(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {
        
        guard let list = arguments as? [[String: String]] else {
            result(["code": PluginState.failed, "data": ""])
            return
        }
        
        contactList = list
        
        // Start the contacts sync
        YCProduct.startSendAddressBook { [weak self] state, response in
            
            guard state == .succeed else {
                result(["code": PluginState.failed, "data": ""])
                return
            }
            
            sendContactIndex = 0
            self?.sendContactDetailInfo(result)
        }
    
    }
    
    
    /// Send the details
    private func sendContactDetailInfo(_ result: @escaping FlutterResult) {
    
        if sendContactIndex >= contactList.count {
            
            sendContactIndex = 0
            
            YCProduct.stopSendAddressBook { state, response in
                
                guard state == .succeed,
                      let flag = response as? YCSyncAddressBookState,
                      flag == YCSyncAddressBookState.end else {
                    
                    result(["code": PluginState.failed, "data": ""])
                    return
                }
                
                result(["code": PluginState.succeed, "data": ""])
            }
            
            return
        }
        
        // Send the detailed data
        let item = contactList[sendContactIndex]
        
        // Start sending
        YCProduct.sendAddressBook(
            phone: (item["phone"] ?? ""),
            name: (item["name"] ?? "")
        ) { state, response in

            guard state == .succeed,
                  let flag = response as? YCSyncAddressBookState,
                  flag == .synchronizing else {

                result(["code": PluginState.failed, "data": ""])
                return
            }

            // Start the next one
            sendContactIndex += 1
            self.sendContactDetailInfo(result)
        }
    }
    
}

// MARK: - JieLi contacts
extension YcProductPlugin {
    
    /// Query the JieLi contacts
    public func queryJieLiDeviceContacts(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {
        
        var items = [[String: Any]]()
        
        YCProduct.queryJLDeviceContactData { datas in
            
            for data in datas {
                
                items.append([
                    "name": data.name,
                    "phone": data.phone
                ])
            }
            
            result(["code": PluginState.succeed, "data": items])
        }
         
        
    }
    
    
    /// Update the JieLi contacts
    public func updateJieLiDeviceContacts(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {
        
        var datas = [YCDeviceContactItem]()
 
        if let list = arguments as? [[String: String]] {
            
            for item in list {
                
                if let name = item["name"],
                   let phone = item["phone"] {
                    
                    let data =
                        YCDeviceContactItem(
                            name: name,
                            phone: phone,
                            isExist: false
                        )
                    
                    datas.append(data)
                }
            
            }
        }
         
    
        YCProduct.syncJLContactInfoToDevice(datas) { isSuccess, progress in
            
            if isSuccess == false {
                result(["code": PluginState.failed, "data": ""])
                return
            }
            
            if progress >= 1.0 {
                
                result(
                    [
                        "code": isSuccess ?
                        PluginState.succeed : PluginState.failed,
                        "data": ""
                    ]
                )
            }
        }
    }
}
