//
//  JL_TypeEnum.h
//  JL_BLEKit
//
//  Created by DFung on 2018/11/29.
//  Copyright © 2018 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JLModel_SmallFile.h>

typedef NS_ENUM(NSInteger, JL_BLEStatus) {
    JL_BLEStatusFound,                      // Device discovered, corresponds to kUI_JL_BLE_FOUND
    JL_BLEStatusPaired,                     // Paired,  corresponds to kUI_JL_BLE_PAIRED
    JL_BLEStatusDisconnected,               // Disconnected, corresponds to kUI_JL_BLE_DISCONNECTED
    JL_BLEStatusOn,                         // Bluetooth on, corresponds to kUI_JL_BLE_ON
    JL_BLEStatusOff,                        // Bluetooth off, corresponds to kUI_JL_BLE_OFF
    JL_BLEStatusUnknown,                    // Unknown state
};
typedef NS_ENUM(NSInteger, JL_DeviceBTStatus) {
    JL_DeviceBTStatusDisconnected   = 0,    // Device classic Bluetooth disconnected
    JL_DeviceBTStatusConnected      = 1,    // Device classic Bluetooth connected
    JL_DeviceBTStatusUnknown,
};
typedef NS_ENUM(UInt8, JL_CMDStatus) {
    JL_CMDStatusSuccess             = 0x00, // Success
    JL_CMDStatusFail                = 0x01, // Failure
    JL_CMDStatusUnknownCmd          = 0x02, // Undefined command
    JL_CMDStatusBusy                = 0x03, // Busy
    JL_CMDStatusNoResponse          = 0x04, // No reply received
    JL_CMDStatusCrcErr              = 0x05, // CRC error
    JL_CMDStatusDataCrcErr          = 0x06, // Data CRC error
    JL_CMDStatusParamErr            = 0x07, // Parameter error
    JL_CMDStatusOverLimit           = 0x08, // Data overflow
    JL_CMDStatusLrcError            = 0x09, // Error getting LRC
    JL_CMDStatusUnknown,
};
typedef void(^JL_CMD_RESPOND)(JL_CMDStatus status, uint8_t sn, NSData* __nullable data);

//---------------------------------------------------------//

typedef NS_ENUM(UInt8,JLDevSpecialType) {
    /// Ordinary normal device
    JLDevSpecialType_Normal = 0x00,
    /// Reconnect device
    JLDevSpecialType_Reconnect = 0x01,
};

typedef NS_ENUM(int64_t,JL_CLASS) {
    JL_CLASS_SmallFile      = 0,
    JL_CLASS_File           = 1,
    JL_CLASS_OTA            = 2,
    JL_CLASS_Flash          = 3,
    JL_CLASS_ChargingBin    = 4,
    JL_CLASS_AlarmClock     = 5,
    JL_CLASS_Light          = 6,
    JL_CLASS_Tws            = 7,
    JL_CLASS_SoundCard      = 8,
    JL_CLASS_Call           = 9,
    JL_CLASS_Speex          = 10,
    JL_CLASS_Lrc            = 11,
    JL_CLASS_FindDevice     = 12,
    JL_CLASS_MusicControl   = 13,
    JL_CLASS_Fm             = 14,
    JL_CLASS_SystemEQ       = 15,
    JL_CLASS_SystemTime     = 16,
    JL_CLASS_SystemVolume   = 17,
    JL_CLASS_Custom         = 18,
    JL_CLASS_Batch          = 19,
    JL_CLASS_DeviceLogs     = 20,
    JL_CLASS_BigData        = 21,
};

//---------------------------------------------------------//


/// Command initiator
typedef NS_ENUM(UInt8, JLCMDOriginator) {
    /// Initiated by the SDK
    JLCMDOriginatorApp = 0x00,
    /// Initiated by the device
    JLCMDOriginatorDevice = 0x01
};
