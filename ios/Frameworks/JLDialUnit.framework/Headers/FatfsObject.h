//
//  FatfsObject.h
//  JLDialUnit
//
//  Created by JieLi Technology on 2021/7/20.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_BLEKit.h>
#import <ZipZap/ZipZap.h>


NS_ASSUME_NONNULL_BEGIN

@interface FatfsObject : NSObject

#pragma mark ---> FATFS API
/// Input the command center class, in JL_Entity.
/// @param manager Command center class
+(void)makeCmdManager:(JL_ManagerM*)manager;

/// Returns the current JL_ManagerM
+(JL_ManagerM*)outputCmdManager;

/// Set the size of the external Flash and the size of the FATFS.
/// @param flashSize Flash size
/// @param fatsSize Size of the FATFS
+(BOOL)makeFlashSize:(uint32_t)flashSize
            FatsSize:(uint32_t)fatsSize;

/// Get the files on the Flash
/// @param path Array of file names, in which "JL" and "FONT" cannot be operated on.
+(NSArray*)makeListPath:(NSString*)path;

typedef void(^FatfsCreateFile_BK)(float progress);
/// Add a new file
/// @param path "/file name"
/// @param data File data content
/// @param result Progress
+(BOOL)makeCreateFile:(NSString*)path
              Content:(NSData* __nullable)data
               Result:(FatfsCreateFile_BK __nullable)result;

typedef void(^FatfsReplaceFile_BK)(float progress);
/// Replace a file
/// @param path "/file name"
/// @param data File data content
+(BOOL)makeReplaceFile:(NSString*)path
               Content:(NSData* __nullable)data
                Result:(FatfsReplaceFile_BK __nullable)result;

/// Delete a file
/// @param path "/file name"
+(BOOL)makeRemoveFile:(NSString*)path;

/*---------------------------------------------------------------------------------
 FatSize -- the size the FAT file system considers itself to be
 Because the device's FAT entries are size-aligned to 4K, the FAT system is considered to occupy more space than the actual FLASH size
 f_getfree returns the number of clusters of free space that the FAT file system thinks it has, some of which do not actually exist on the Flash
 So that part has to be subtracted
 The calculation is as follows:
 FatUsed = FatSize - FreeSize
 FlashRemainSize = FlashSize - FatUsed
 ----------------------------------------------------------------------------------*/
/// Get the free space of the FATFS system, "FreeSize".
+(uint32_t)makeGetFree;

/// View the watch's internal version
/// @param path File path
+(NSString*)makeVersionWatch:(NSString*)path;

/// Get the first 512 bytes of a file
/// @param path File path
+(NSData *)makeFileHead:(NSString*)path;

/// Read a file
/// @param path File path
+(NSData*)makeFileContent:(NSString*)path;

/// Decompress the resource file
/// @param path File path
/// @param aimDirection Destination path
+(NSArray*)unzipFileAtPath:(NSString *)path toDestination:(NSString *)aimDirection;

/// Reset the external flash
+(BOOL)makeResetFlash;

@end

NS_ASSUME_NONNULL_END

