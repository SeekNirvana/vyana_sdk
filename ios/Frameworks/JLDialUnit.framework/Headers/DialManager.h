//
//  DialManager.h
//  JLDialUnit
//
//  Created by JieLi Technology on 2021/7/20.
//

#import <Foundation/Foundation.h>
#import <JLDialUnit/FatfsObject.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, DialOperateType) {
    DialOperateTypeNoSpace     = 0,     // Insufficient space
    DialOperateTypeDoing       = 1,     // Operation in progress
    DialOperateTypeFail        = 2,     // Operation failed
    DialOperateTypeSuccess     = 3,     // Operation succeeded
    DialOperateTypeUnnecessary = 4,     // No need to open the file system again
    DialOperateTypeResetFial   = 5,     // Failed to reset the file system
    DialOperateTypeNormal      = 6,     // File system is normal
    DialOperateTypeCmdFail     = 7,     // Process command execution failed
};
typedef NS_ENUM(NSInteger, DialUpdateResult) {
    DialUpdateResultFinished    = 0,    // Resource update complete
    DialUpdateResultNewest      = 1,    // Resources are already up to date
    DialUpdateResultInvalid     = 2,    // Invalid resource
    DialUpdateResultEmpty       = 3,    // Resource is empty
    DialUpdateResultReplace     = 4,    // Resource replaced
    DialUpdateResultAdd         = 5,    // Resource added
    DialUpdateResultNoSpace     = 6,    // Insufficient space
    DialUpdateResultZipError    = 7,    // ZIP resource file error
    DialUpdateResultCompareFail = 8,    // Watch face resource comparison failed
};
typedef void(^DialOperateBK)(DialOperateType type, float progress);
typedef void(^DialListBK)(DialOperateType type, NSArray* __nullable array);
typedef void(^DialUpdateBK)(DialUpdateResult updateResult,
                            NSArray* __nullable array,
                            NSInteger index ,float progress);

@interface DialManager : NSObject

// Open the watch face file system
#pragma mark - Must be called once after a successful connection!
+(void)openDialFileSystemWithCmdManager:(JL_ManagerM *)manager withResult:(DialOperateBK)result;

// Reset the watch face system
+(void)resetDialFileSystemWithCmdManager:(JL_ManagerM *)manager withResult:(DialOperateBK)result;

/// Query a file
+(void)listFile:(DialListBK __nullable)result;

/// Add a file
/// @param file The file name needs a leading slash, like @"/WACTH1".
/// @param content File data
/// @param result Operation callback
+(void)addFile:(NSString*)file
       Content:(NSData*)content
        Result:(DialOperateBK)result;

/// Delete a file
/// @param file  The file name needs a leading slash, like @"/WACTH1".
/// @param result Operation callback
+(void)deleteFile:(NSString*)file
           Result:(DialOperateBK)result;

/// Replace a file
/// @param file  The file name needs a leading slash, like @"/WACTH1".
/// @param content File data
/// @param result Operation callback
+(void)repaceFile:(NSString*)file
          Content:(NSData*)content
           Result:(DialOperateBK)result;

/// Format the external Flash
/// @param handle   Device handle
/// @param result   Operation callback
+(void)formatFlash:(NSString*)handle Result:(DialOperateBK)result;

/// Update the device's watch face resources (asynchronous call)
/// @param path     Resource file
/// @param array   Watch face list (current)
/// @param result   Update result
+(void)updateResourcePath:(NSString*)path
                     List:(NSArray*)array
                   Result:(DialUpdateBK)result;

#pragma mark -
/// Delete a file
/// @param fileModel JLModel_File type
/// @param result Operation callback
+(void)deleteDialResourceWithFileModel:(JLModel_File*)fileModel Result:(DialOperateBK)result;
+(void)setFileSize:(uint32_t)size FileName:(NSString*)fileName;
+(uint32_t)getSizeOfFileName:(NSString*)fileName;

@end

NS_ASSUME_NONNULL_END
