//
//  JL_FileManager.h
//  JL_BLEKit
//
//  Created by Ling Xuanfeng on 2021/12/13.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JLModel_File.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN
// MARK: - Enums
typedef NS_ENUM(UInt8, JL_FileOperationEnvironmentType) {
    JL_FileOperationEnvironmentTypeBigFileTransmission      = 0x00, // Large file transfer
    JL_FileOperationEnvironmentTypeDeleteFile               = 0x01, // Delete a file
    JL_FileOperationEnvironmentTypeFormatting               = 0x02, // Format
    JL_FileOperationEnvironmentTypeFatfsTransmission        = 0x03, // FAT file transfer
};
typedef NS_ENUM(UInt8, JL_DeleteFileLastType) {
    JL_DeleteFileLastTypeIsNotLast                  = 0x00, // Not the last file
    JL_DeleteFileLastTypeIsLast                     = 0x01, // Is the last file
};
typedef NS_ENUM(UInt8, JL_BrowseReason) {
    JL_BrowseReasonCommandEnd       = 0,    // Finished reading the file requested by the current command
    JL_BrowseReasonFolderEnd        = 1,    // Finished reading the files of the current directory
    JL_BrowseReasonPlaySuccess      = 2,    // Play request succeeded
    JL_BrowseReasonBusy             = 3,    // Device busy
    JL_BrowseReasonDataFail         = 4,    // Failed to send directory data
    JL_BrowseReasonReading          = 0x0f, // Reading in progress
    JL_BrowseReasonUnknown,                 // Unknown reason
};
typedef NS_ENUM(UInt8, JL_FileContentResult) {
    JL_FileContentResultStart       = 0x00, // Start transfer
    JL_FileContentResultReading     = 0x01, // Reading
    JL_FileContentResultEnd         = 0x02, // Reading finished
    JL_FileContentResultCancel      = 0x03, // Cancel reading
    JL_FileContentResultFail        = 0x04, // Reading failed
    JL_FileContentResultNull        = 0x05, // File does not exist
    JL_FileContentResultDataError   = 0x06, // Data error
    JL_FileContentResultCrcFail     = 0x07, // CRC check failed
};
typedef NS_ENUM(UInt8, JL_FileDataType) {
    JL_FileDataTypeDo               = 0,    // Start transferring file data
    JL_FileDataTypeDone             = 1,    // End transferring file data
    JL_FileDataTypeDoing            = 2,    // Transferring file data
    JL_FileDataTypeCancel           = 3,    // Cancel transferring file data
    JL_FileDataTypeError            = 4,    // Error transferring file data
    JL_FileDataTypeUnknown,
};
typedef NS_ENUM(UInt8, JL_BigFileTransferCode) {
    JL_BigFileTransferCodeSuccess       = 0x00, // Success
    JL_BigFileTransferCodeFail          = 0x01, // Write failed
    JL_BigFileTransferCodeOutOfRange    = 0x02, // Data out of range
    JL_BigFileTransferCodeCrcFail       = 0x03, // CRC check failed
    JL_BigFileTransferCodeOutOfMemory   = 0x04, // Out of memory
};
typedef NS_ENUM(UInt8, JL_BigFileResult) {
    JL_BigFileTransferStart         = 0x00, // Start large file data transfer
    JL_BigFileTransferDownload      = 0x01, // Transfer large file payload data
    JL_BigFileTransferEnd           = 0x02, // End large file data transfer
    JL_BigFileTransferOutOfRange    = 0x03, // Large file transfer data out of range
    JL_BigFileTransferFail          = 0x04, // Large file transfer failed
    JL_BigFileCrcError              = 0x05, // Large file check failed
    JL_BigFileOutOfMemory           = 0x06, // Insufficient space
    JL_BigFileTransferCancel        = 0x07, // Cancel transfer
    JL_BigFileTransferNoResponse    = 0xF1, // No response from the device
};

// MARK: - Callbacks

typedef void(^JL_FILE_BK)(NSArray* __nullable array,JL_BrowseReason reason);
typedef void(^JL_FILE_CONTENT_BK)(JL_FileContentResult result, uint32_t size, NSData* __nullable data, float progress);
typedef void(^JL_FILE_DATA_BK)(NSData* __nullable data, NSString* __nullable path, uint16_t size, JL_FileDataType type);
typedef void(^JL_BIGFILE_BK)(NSArray* __nullable array);
typedef void(^JL_BIGFILE_RT)(JL_BigFileResult result, float progress);


/// Operation class for file browsing, download, upload, deletion and related tasks
@interface JL_FileManager : JL_FunctionBaseManager

/// Timeout duration
@property(nonatomic,assign)NSInteger maxTimeout;

/// Whether the large file name uses another encoding
/// Default: false
/// Short file name: GBK  CFStringConvertEncodingToNSStringEncoding(kCFStringEncodingGB_18030_2000)
/// Long file name: Unicode16L (NSUTF16LittleEndianStringEncoding)
///Other: true
/// The encodeType property value must be set; the default is Unicode16L
@property(nonatomic,assign)BOOL isOtherEncode;

/// Encoding used for large file names
/// default :NSUTF16LittleEndianStringEncoding
@property(nonatomic,assign)NSStringEncoding encodeType;

/// Stop timeout counting
- (void)closeTimer;


// MARK: - Browse directory

/// Start browsing the file directory
/// - Parameters:
///   - model: file Model
///   - number: number to read; fewer than 20 entries per request is recommended
///   - result: operation result callback
-(void)cmdBrowseModel:(JLModel_File*)model
               Number:(uint8_t)number
               Result:(JL_CMD_RESPOND __nullable)result;

/// Listen for directory data callback
/// - Parameter result: callback content
-(void)cmdBrowseMonitorResult:(JL_FILE_BK __nullable)result;



// MARK: -  Delete files

/// Delete files (must be executed asynchronously)
/// @param array array of file Models
-(BOOL)cmdDeleteFileModels:(NSArray*)array;

/// Delete a single JLModel_File file
/// @param model file object JLModel_File
/// @param last whether it is the last file
/// @param result callback for successful deletion
-(void)cmdDeleteFile:(JLModel_File*)model
             IsLast:(JL_DeleteFileLastType)last
             Result:(JL_CMD_RESPOND __nullable)result;

/// Delete a file by name
/// Supported by some devices only (the device's file system must support unique file names)
/// - Parameters:
///   - name: file name
///   - result: callback result
-(void)cmdFileDeleteWithName:(NSString*)name Result:(JL_CMD_RESPOND __nullable)result;



/// Format the device
/// @param handle device handle
/// @param result format callback
-(void)cmdDeviceFormat:(NSString*)handle Result:(JL_CMD_RESPOND __nullable)result;

/// Clear the device music cache records
/// @param type card type
-(void)cmdCleanCacheType:(JL_CardType)type;


// MARK: - Communication file handle related

/// Set the file transfer handle
/// Large file transfer, set the current transfer handle
/// - Parameter currentFileHandleType: transfer handle
- (void)setCurrentFileHandleType:(JL_FileHandleType)currentFileHandleType;

/// Get the current transfer file handle
- (JL_FileHandleType)getCurrentFileHandleType;

/// Handle data for file transfer
- (NSData *)currentDeviceHandleData;

/// Set the storage device currently in use
/// @param devHandle storage device handle
/// See the device handle content obtained from JLModel_Device
/// @param result command result callback
-(void)cmdSetDeviceStorage:(NSData *)devHandle Result:(JL_CMD_RESPOND)result;


// MARK: - File transfer firmware-->APP

/// Listen for file data firmware-->APP
/// - Parameter result: callback listening for data content
-(void)cmdFileDataMonitorResult:(JL_FILE_DATA_BK __nullable)result __attribute__((deprecated("This method is deprecated. Use newMethod cmdFileReadContentWithName:(NSString*)name Result:(JL_FILE_CONTENT_BK __nullable)result")));

/// App replies to the device's file transfer request firmware-->APP
/// Allow file data transfer
-(void)cmdAllowFileData __attribute__((deprecated("This method is deprecated. Use newMethod cmdFileReadContentWithName:(NSString*)name Result:(JL_FILE_CONTENT_BK __nullable)result")));

/// App replies to the device's file transfer request firmware-->APP
/// Refuse file data transfer
-(void)cmdRejectFileData __attribute__((deprecated("This method is deprecated. Use newMethod cmdFileReadContentWithName:(NSString*)name Result:(JL_FILE_CONTENT_BK __nullable)result")));

/// Transfer file data firmware-->APP
/// Stop transferring file data
-(void)cmdStopFileData __attribute__((deprecated("This method is deprecated. Use newMethod cmdFileReadContentCancel")));

/// Read file content from the external card firmware-->APP
/// This method is for some devices (the device file system must support unique file names)
/// - Parameters:
///   - name: file name
///   - result: callback result
-(void)cmdFileReadContentWithName:(NSString*)name Result:(JL_FILE_CONTENT_BK __nullable)result;

/// Read file content from the external card by cluster number firmware-->APP
/// - Parameters:
///   - fileClus: file cluster number
///   - result: callback
- (void)cmdFileReadContentWithFileClus:(uint32_t)fileClus Result:(JL_FILE_CONTENT_BK __nullable)result;

/// Cancel reading file content from the external card
-(void)cmdFileReadContentCancel;


// MARK: - File transfer APP-->firmware

/// Request to transfer a file to the device
/// - Parameters:
///   - size: file size
///   - path: storage path
-(void)cmdFileDataSize:(uint8_t)size
              SavePath:(NSString*)path __attribute__((deprecated("This method is deprecated. Use newMethod cmdBigFileData:(NSString *)path WithFileName:(NSString *)fileName                                                                 Result:(JL_BIGFILE_RT __nullable)result")));


/// Push file data to the device
/// - Parameter data: file data
-(void)cmdPushFileData:(NSData*)data __attribute__((deprecated("This method is deprecated. Use newMethod cmdBigFileData:(NSString *)path WithFileName:(NSString *)fileName                                                               Result:(JL_BIGFILE_RT __nullable)result")));


/// Large file transfer App-->firmware
/// - Parameters:
///   - path: path of the local large file
///   - fileName: target file path
///   To specify a folder path, you can use Download/abc/def.txt
///   Otherwise you can just add def.txt and the system stores it in the default folder
///   - result: callback result
-(void)cmdBigFileData:(NSString *)path WithFileName:(NSString *)fileName
               Result:(JL_BIGFILE_RT __nullable)result;

/// Cancel file transfer App-->firmware
-(void)cmdStopBigFileData;

/// Notify the firmware to prepare the environment
/// - Parameters:
///   - environment: 
///   0: large file transfer
///   1: delete file
///   2: format
///   - result: callback result
-(void)cmdPreEnvironment:(JL_FileOperationEnvironmentType)environment Result:(JL_CMD_RESPOND __nullable)result;



@end

NS_ASSUME_NONNULL_END
