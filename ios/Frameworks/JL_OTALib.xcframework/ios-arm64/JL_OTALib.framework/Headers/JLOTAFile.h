//
//  JLOTAFile.h
//  JL_OTALib
//
//  Created by EzioChan on 2024/7/26.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_OTAUrlResult) {
    JL_OTAUrlResultSuccess          = 0x00, // OTA file obtained successfully
    JL_OTAUrlResultFail             = 0x01, // Failed to obtain the OTA file
    JL_OTAUrlResultDownloadFail     = 0x02, // OTA file download failed
};

typedef void(^JL_OTA_URL)(JL_OTAUrlResult result,
                          NSString* __nullable version,
                          NSString* __nullable url,
                          NSString* __nullable explain);

@interface JLOTAFile : NSObject


#pragma mark -File download
/**
 File download
 @param key Authorization key
 @param code Authorization code
 @param result reply
 */
-(void)cmdGetOtaFileKey:(NSString*)key
                   Code:(NSString*)code
                 Result:(JL_OTA_URL __nullable)result;

/**
 OTA upgrade file download [MD5]
@param key Authorization key
@param code Authorization code
@param hash  MD5 value
@param result reply
*/
-(void)cmdGetOtaFileKey:(NSString*)key
                   Code:(NSString*)code
                   hash:(NSString*)hash
                 Result:(JL_OTA_URL __nullable)result;

@end

NS_ASSUME_NONNULL_END
