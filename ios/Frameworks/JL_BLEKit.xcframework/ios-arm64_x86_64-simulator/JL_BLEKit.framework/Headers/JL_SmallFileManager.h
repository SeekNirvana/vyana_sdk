//
//  JL_SmallFileManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/12/13.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JLModel_SmallFile.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_SmallFileOperate) {
    JL_SmallFileOperateFail        = 0x00, // Failure
    JL_SmallFileOperateDoing       = 0x01, // Operation in progress
    JL_SmallFileOperateSuceess     = 0x02, // Success
    JL_SmallFileOperateUnknown     = 0x03, // Unknown
    JL_SmallFileOperateExcess      = 0x04, // Limit exceeded
    JL_SmallFileOperateCrcError    = 0x05, // CRC error
    JL_SmallFileOperateTimeout     = 0x06, // Timeout
};
typedef void(^JL_SMALLFILE_DEL)(JL_SmallFileOperate status);
typedef void(^JL_SMALLFILE_READ)(JL_SmallFileOperate status,
                                 float progress, NSData* __nullable data);
typedef void(^JL_SMALLFILE_NEW)(JL_SmallFileOperate status,
                                 float progress, uint16_t fileID);
typedef void(^JL_SMALLFILE_UPDATE)(JL_SmallFileOperate status,
                                 float progress);
typedef void(^JL_SMALLFILE_LIST)(NSArray <JLModel_SmallFile*>* __nullable array);
typedef void(^JL_SMALLFILE_RT)(uint8_t flag, uint16_t fileID,NSData* __nullable data);

@interface JL_SmallFileManager : JL_FunctionBaseManager

#pragma mark - Query files

/// Query a file
/// @param type file type
/// Besides the existing file types, the type can be extended with any Uint8 value
/// @param result list callback
-(void)cmdSmallFileQueryType:(JL_SmallFileType)type
                      Result:(JL_SMALLFILE_LIST __nullable)result;

#pragma mark - Delete file

/// Delete a file
/// @param file file model: JLModel_SmallFile
/// @param result operation result callback
-(void)cmdSmallFileDelete:(JLModel_SmallFile*)file Result:(JL_SMALLFILE_DEL)result;

#pragma mark - Read file

/// Read file
/// @param file file model: JLModel_SmallFile
/// @param result callback for file data and progress, delivered packet by packet.
-(void)cmdSmallFileRead:(JLModel_SmallFile*)file
                 Result:(JL_SMALLFILE_READ)result;

-(void)cmdSmallFileReadSync:(JLModel_SmallFile*)file
                     Result:(JL_SMALLFILE_READ)result;// Sync

#pragma mark - Add file

/// Add a new file
/// @param data file data
/// @param type file type
/// @param result callback result, including packet progress
-(void)cmdSmallFileNew:(NSData*)data
                  Type:(JL_SmallFileType)type
                Result:(JL_SMALLFILE_NEW)result;

-(void)cmdSmallFileNewSync:(NSData*)data
                      Type:(JL_SmallFileType)type
                    Result:(JL_SMALLFILE_NEW)result;

#pragma mark - Update file

/// Update file
/// @param file file model: JLModel_SmallFile
/// @param data file data
/// @param result progress callback
-(void)cmdSmallFileUpdate:(JLModel_SmallFile*)file
                     Data:(NSData*)data
                   Result:(JL_SMALLFILE_UPDATE)result;

-(void)cmdSmallFileUpdateSync:(JLModel_SmallFile*)file
                         Data:(NSData*)data
                       Result:(JL_SMALLFILE_UPDATE)result;

#pragma mark - Low-level API

/// Read file, lower-level API
/// @param type file type
/// @param fileId file ID
/// @param offset offset value
/// @param fileSize data size
/// @param flag whether it is the first packet query
/// @param result file result callback
-(void)cmdSmallFileReadType:(uint8_t)type
                     FileID:(uint16_t)fileId
                     Offset:(uint16_t)offset
                   FileSize:(uint16_t)fileSize
                       Flag:(uint8_t)flag
                     Result:(JL_SMALLFILE_RT __nullable)result;


/// Insert a new file, lower-level API
/// @param type file type
/// @param offset offset value
/// @param fileSize data size
/// @param crc16 crc check code
/// @param data data to insert
/// @param result Callback result
-(void)cmdSmallFileNewType:(uint8_t)type
                    Offset:(uint16_t)offset
                  FileSize:(uint16_t)fileSize
                     Crc16:(uint16_t)crc16
                  FileData:(NSData*)data
                    Result:(JL_SMALLFILE_RT __nullable)result;

/// Update file, lower-level API
/// @param type file type
/// @param fileId file ID
/// @param offset offset value
/// @param fileSize size of the data packet
/// @param crc16 crc check of the data packet
/// @param data data packet
/// @param result Callback result
-(void)cmdSmallFileUpdateType:(uint8_t)type
                       FileID:(uint16_t)fileId
                       Offset:(uint16_t)offset
                     FileSize:(uint16_t)fileSize
                        Crc16:(uint16_t)crc16
                     FileData:(NSData*)data
                       Result:(JL_SMALLFILE_RT __nullable)result;

/// Delete small file, lower-level API
/// @param type file type
/// @param fileId file id
/// @param result Callback result
-(void)cmdSmallFileDeleteType:(uint8_t)type
                       FileID:(uint16_t)fileId
                       Result:(JL_SMALLFILE_RT __nullable)result;

-(void)closeTimer;
@end

NS_ASSUME_NONNULL_END
