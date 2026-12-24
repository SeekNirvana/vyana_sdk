//
//  YCWatchFaceManager.h
//  YCProductSDK
//
//  Created by macos on 2021/12/1.
//

#import <Foundation/Foundation.h>
#import "modify.h"

NS_ASSUME_NONNULL_BEGIN

@interface YCWatchFaceManager : NSObject

/// Get the original image size
+ (bmp_info_t)getOriginalPictureSize:(NSData *)fileData;

/// Get the thumbnail size
+ (bmp_info_t)getThumbnailSize:(NSData *)fileData;

/// Modify watch face info
/// @param fileData Binary of the bin file
/// @param imageData Binary data of the image in RGB888 format
/// @param x X coordinate of the time
/// @param y Y coordinate of the time
/// @param red Color
/// @param green Color
/// @param blue Color
/// @param isFlipColor Whether to invert the color
+ (NSData *)modifyWatchFace:(NSData *)fileData
                   fileSize:(NSInteger)fileSize
                  imageData:(NSData *)imageData
                  imageSize:(int)imageSize
              thumbnailData:(NSData *)thumbnailData
              thumbnailSize:(int)thumbnailSize
                      timeX:(int)x
                      timeY:(int)y
                        red:(Byte)red
                      green:(Byte)green
                       blue:(Byte)blue
                isFlipColor:(BOOL)isFlipColor;

@end

NS_ASSUME_NONNULL_END
