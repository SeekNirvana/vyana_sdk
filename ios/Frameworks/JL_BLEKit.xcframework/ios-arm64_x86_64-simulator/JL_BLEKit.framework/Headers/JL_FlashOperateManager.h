//
//  JL_FlashOperateManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/12/13.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN

#pragma mark - External FLASH operation commands
typedef NS_ENUM(UInt8, JL_FlashOperationOPType) {
    JL_FlashOperationOPTypeWriteData             = 0x00, // Write data
    JL_FlashOperationOPTypeReadData              = 0x01, // Read data
    JL_FlashOperationOPTypeInsertFile            = 0x02, // Insert a file
    JL_FlashOperationOPTypeDialOperation         = 0x03, // Watch face operation
    JL_FlashOperationOPTypeEraseData             = 0x04, // Erase data
    JL_FlashOperationOPTypeDeleteFile            = 0x05, // Delete a file
    JL_FlashOperationOPTypeWriteFileProtection   = 0x06, // Write file protection
    JL_FlashOperationOPTypeUpdateDialResource    = 0x07, // Update watch face resources
    JL_FlashOperationOPTypeCheckWriteDataSuccess = 0x08, // Query whether the data was written successfully
    JL_FlashOperationOPTypeUpdateResourceFlag    = 0x09, // Upgrade resource flag operation
    JL_FlashOperationOPTypeRestoreSystem         = 0x0A, // Restore the system
    JL_FlashOperationOPTypeGetFileInfo           = 0x0B, // Get file information
    JL_FlashOperationOPTypeGetRemainingSpace     = 0x0C, // Get remaining space
    JL_FlashOperationOpTypeGetSourceStorageInfo  = 0x0D, // Get source storage information
};

typedef NS_ENUM(UInt8, JL_DialSetting) {
    JL_DialSettingReadCurrentDial               = 0x00, // Read the current watch face
    JL_DialSettingSetDial                       = 0x01, // Set the watch face
    JL_DialSettingVersion                       = 0x03, // Get extra watch face information, such as version
    JL_DialSettingActivateCustomDial            = 0x04, // Activate custom watch face
    JL_DialSettingGetDialName                   = 0x05, // Get the corresponding custom watch face name
};
typedef NS_ENUM(UInt8, JL_FlashOperateFlag) {
    JL_FlashOperateFlagFinish           = 0x00, // End
    JL_FlashOperateFlagStart            = 0x01, // Start
};

@interface JL_FlashOperateManager : JL_FunctionBaseManager

typedef void(^JL_FlashInfo_BK)(JLModel_Flash* __nullable model);
typedef void(^JL_FlashWrite_BK)(uint8_t flag);
typedef void(^JL_FlashWriteStatus_BK)(uint8_t flag,uint16_t leftSize);
typedef void(^JL_FlashWriteSize_BK)(uint8_t flag,uint32_t size);
typedef void(^JL_FlashRead_BK)(uint8_t flag,NSData *__nullable data);
typedef void(^JL_FlashAddOrDel_BK)(uint8_t flag);
typedef void(^JL_FlashWatch_BK)(uint8_t flag, uint32_t size,
                                NSString *__nullable path,
                                NSString *__nullable describe);
typedef void(^JL_FlashClean_BK)(uint8_t flag);
typedef void(^JL_FlashProtect_BK)(uint8_t flag);
typedef void(^JL_FlashUpdate_BK)(uint8_t flag);
typedef void(^JL_FlashFileInfo_BK)(uint32_t size,uint16_t crc16);
typedef void(^JL_FlashLeftSize_BK)(uint32_t leftSize);

/// Flash Info 
@property(nonatomic,strong)JLModel_Flash *flashInfo;

#pragma mark ---> Get external Flash information
/**
 Get external Flash information
 @param result reply
 */
-(void)cmdGetFlashInfoResult:(JL_FlashInfo_BK __nullable)result;

#pragma mark ---> Write data to Flash
/**
 Write data to Flash
 @param data        data
 @param offset   offset
 @param mtu         size of each packet
 @param result   reply
 */
-(void)cmdWriteToFlashAllData:(NSData*)data
                       Offset:(uint32_t)offset
                          Mtu:(uint16_t)mtu
                       Result:(JL_FlashWriteSize_BK __nullable)result;

#pragma mark ---> Read data from Flash
/**
 Read data from Flash
 @param offset  offset
 @param size    size
 @param mtu     size of each packet
 @param result  reply
 */
-(void)cmdReadFromFlashAllDataOffset:(uint32_t)offset
                                Size:(uint16_t)size
                                 Mtu:(uint16_t)mtu
                              Result:(JL_FlashRead_BK __nullable)result;

#pragma mark ---> [Start/end] add watch face (file)
/**
 Start/end inserting a file
 @param path        path
 @param size        size
 @param flag        start: 0x01  end: 0x00
 @param result    reply
 */
-(void)cmdInsertFlashPath:(NSString* __nullable)path
                     Size:(uint32_t)size
                     Flag:(JL_FlashOperateFlag)flag
                   Result:(JL_FlashAddOrDel_BK __nullable)result;

#pragma mark ---> Set watch face (file)

/**
 Watch face operation
 @param path    path
 @param flag    0x00: read the current watch face
                0x01: set the watch face
                0x03: get extra watch face information, such as version
                0x04: activate custom watch face
                0x05: get the corresponding custom watch face name
 @param result  reply
 */
-(void)cmdWatchFlashPath:(NSString*__nullable)path
                    Flag:(JL_DialSetting)flag
                  Result:(JL_FlashWatch_BK __nullable)result;

#pragma mark ---> Device updates watch face (file) [kJL_MANAGER_WATCH_FACE]?// Returns a string
extern NSString *kJL_MANAGER_WATCH_FACE;

#pragma mark ---> [Start/end] delete watch face (file)
/**
 Start/end deleting a file
 @param path        path
 @param flag        start: 0x01  end: 0x00
 @param result    reply
 */
-(void)cmdDeleteFlashPath:(NSString* __nullable)path
                     Flag:(JL_FlashOperateFlag)flag
                   Result:(JL_FlashAddOrDel_BK __nullable)result;

#pragma mark ---> External Flash [write protection] operation
/**
 Start/end
 @param flag        start: 0x01  end: 0x00
 */
-(void)cmdWriteProtectFlashFlag:(JL_FlashOperateFlag)flag Result:(JL_FlashProtect_BK __nullable)result;

#pragma mark ---> External Flash [resource update] operation
/**
 Start/end updating the UI
 @param flag        start: 0x01  end: 0x00
 */
-(void)cmdUpdateResourceFlashFlag:(JL_FlashOperateFlag)flag Result:(JL_FlashUpdate_BK __nullable)result __attribute__((deprecated ( "The current interface is about to be canceled in version 2.0.0, please use cmdUpdateResourceFlashFlagAsync:Result:  instead")));
-(void)cmdUpdateResourceFlashFlag:(JL_FlashOperateFlag)flag;
/// External Flash (resource update) operation
/// Asynchronous callback
/// - Parameters:
///   - flag: flag
///   - result: operation result
-(void)cmdUpdateResourceFlashFlagAsync:(JL_FlashOperateFlag)flag Result:(JL_FlashUpdate_BK __nullable)result;

#pragma mark ---> Disconnect, handle FATFS.
-(void)cmdFlashActionDisconnect;

#pragma mark ---> External Flash watch resource update flag
-(void)cmdWatchUpdateResource __attribute__((deprecated ( "The current interface is about to be canceled in version 2.0.0, please use cmdWatchUpdateResourceWith:(JL_CMD_RESPOND __nullable)result instead")));

/// Turn on the device upgrade resource flag operation
/// - Parameter result: device reply result
/// When the cmd code replied by the device is non-zero, it is an abnormal end and the upgrade cannot continue
-(void)cmdWatchUpdateResourceWith:(JL_CMD_RESPOND __nullable)result;

#pragma mark ---> External Flash restore system
-(void)cmdFlashRecovery;

#pragma mark ---> External Flash get file information
-(void)cmdFlashInformationOfFile:(NSString*)file Result:(JL_FlashFileInfo_BK)result;

#pragma mark ---> External Flash remaining space
-(void)cmdFlashLeftSizeResult:(JL_FlashLeftSize_BK)result;

/// Get the resource storage space
/// For example: res_space= 8192 (Kb), i.e. realSize = res_space* 1024= 8192 * 1024 = 8Mb
/// - Parameter result: reply
-(void)cmdFlashGetSourceStorageInfo:(JL_FlashLeftSize_BK)result;
@end

NS_ASSUME_NONNULL_END
