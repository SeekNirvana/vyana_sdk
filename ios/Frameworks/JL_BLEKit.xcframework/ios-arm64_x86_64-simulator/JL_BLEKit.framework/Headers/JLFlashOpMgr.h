//
//  JLFlashOpMgr.h
//  JL_BLEKit
//
//  Created by EzioChan on 2025/3/14.
//  Copyright © 2025 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_BLEKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Watch face operation type
typedef NS_ENUM(NSUInteger, FlashDialOperationType) {
    ///< Read the current watch face
    FlashDialOperationTypeReadCurrent = 0,
    ///< Set the watch face
    FlashDialOperationTypeSet,
    ///< Notify the watch face
    FlashDialOperationTypeNotify,
    ///< Get extra watch face information
    FlashDialOperationTypeGetExtraInfo,
    ///< Activate a custom watch face (set the watch face background)
    FlashDialOperationTypeActivateCustom,
    ///< Get the watch face background
    FlashDialOperationTypeGetBackground
};

/// Device Flash operations
@interface JLFlashOpMgr : NSObject

/// Timeout
@property(nonatomic, assign)NSInteger timeOutMax;

/// Get Flash information
/// - Parameters:
///   - managerM: Bluetooth management object
///   - result: callback
-(void)flashGetInfoMode:(JL_ManagerM *)managerM
                 Result:(void (^)(JLModel_Flash *_Nullable model, NSError *_Nullable error))result;
/// Write data
/// @param managerM Bluetooth manager
/// @param offset Offset
/// @param data Data to write
/// @param isLast Whether this is the last time
/// @param result Callback
- (void)flashWriteData:(JL_ManagerM *)managerM
                Offset:(uint32_t)offset
                  Data:(NSData*)data
                isLast:(BOOL)isLast
                Result:(void (^)(BOOL success, NSError *error))result;
/// Insert a file
/// @param managerM Bluetooth manager
/// @param fileName File name
/// @param fileSize File size
/// @param isLast Whether this is the last time
/// @param result Callback
- (void)flashInsertFile:(JL_ManagerM *)managerM
               fileName:(NSString *)fileName
               fileSize:(uint32_t)fileSize
                 isLast:(BOOL)isLast
                 Result:(void (^)(BOOL, NSError * _Nullable error))result;
/// Operate on a watch face
/// @param managerM Bluetooth manager
/// @param type Operation type
/// @param filePath File path
/// @param result Callback
- (void)flashDialOperation:(JL_ManagerM *)managerM
                      type:(FlashDialOperationType)type
                  filePath:(nullable NSString *)filePath
                    result:(void (^)(BOOL success, NSData *_Nullable response, NSError *_Nullable error))result;
/// Erase data
/// @param managerM Bluetooth manager
/// @param offset Offset
/// @param clusterSize Cluster size
/// @param result Callback
- (void)flashEraseData:(JL_ManagerM *)managerM
                Offset:(uint32_t)offset
           ClusterSize:(uint16_t)clusterSize
                Result:(void (^)(BOOL success, NSError *_Nullable error))result;

/// Delete a file
/// @param managerM Bluetooth manager
/// @param filePath File path
/// @param isStart Whether this is the last time
/// @param result Callback
- (void)flashDeleteFile:(JL_ManagerM *)managerM
               FilePath:(nullable NSString *)filePath
                isStart:(BOOL)isStart
                 Result:(void (^)(BOOL success, NSError *_Nullable error))result;
/// Write protection
/// @param managerM Bluetooth manager
/// @param isEnable Whether to enable
/// @param result Callback
- (void)flashWriteProtect:(JL_ManagerM *)managerM
                 isEnable:(BOOL)isEnable
                   Result:(void (^)(BOOL success, NSError *_Nullable error))result;
/// Update the watch face flag
/// @param managerM Bluetooth manager
/// @param isStart Whether to turn on
/// @param result Callback
- (void)flashUpdateWatchFace:(JL_ManagerM *)managerM
                     isStart:(BOOL)isStart
                      Result:(void (^)(BOOL success, NSError *_Nullable error))result;
/// Query whether the write succeeded, version 0
/// @param managerM Bluetooth manager
/// @param crc16 crc
/// @param result Callback
- (void)flashCheckWriteSuccessV0:(JL_ManagerM *)managerM
                          crc16:(uint16_t)crc16
                         Result:(void (^)(BOOL success, NSError *_Nullable error))result;

/// Query whether the write succeeded, version 1
/// @param managerM Bluetooth manager
/// @param crc16 crc
/// @param isSplit Whether to split into packets
/// @param result Callback
- (void)flashCheckWriteSuccessV1:(JL_ManagerM *)managerM
                           crc16:(uint16_t)crc16
                         isSplit:(BOOL)isSplit
                          Result:(void (^)(BOOL success, uint16_t leftSize, NSError *_Nullable error))result;
/// Set the upgrade resource flag
/// @param managerM Bluetooth manager
/// @param flag flag 0-2
/// flag 0: end
/// flag 1: start
/// flag 2: special upgrade flow enabled
/// @param result Callback
- (void)flashSetUpgradeFlag:(JL_ManagerM *)managerM
                       flag:(uint8_t)flag
                     result:(void (^)(BOOL success, NSError *_Nullable error))result;
/// Get file information
/// @param managerM Bluetooth manager
/// @param filePath File path
/// @param result Callback
- (void)flashGetFileInfo:(JL_ManagerM *)managerM
                filePath:(NSString *)filePath
                  result:(void (^)(uint32_t size, uint16_t crc16, NSError *_Nullable error))result;

/// Get the remaining Flash space
/// @param managerM Bluetooth manager
/// @param result Callback
- (void)flashGetRemainingSpace:(JL_ManagerM *)managerM
                        result:(void (^)(uint32_t clusterLeftNum, NSError *_Nullable error))result;
/// Restore the system
/// @param managerM Bluetooth manager
/// @param result Callback
- (void)flashRestoreSystem:(JL_ManagerM *)managerM
                    result:(void (^)(BOOL success, NSError *_Nullable error))result;

/// Get the resource storage space
/// @param managerM Bluetooth manager
/// @param result Callback
- (void)flashGetResourceSpace:(JL_ManagerM *)managerM
                       result:(void (^)(uint32_t resSpace, NSError *_Nullable error))result;

@end


NS_ASSUME_NONNULL_END
