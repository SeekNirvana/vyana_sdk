//
//  DFImage.h
//  DFUnits
//
//  Created by DFung on 16/1/22.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface DFImage : NSObject



/**
 *  Purpose: compress an image.
 *  @param   srcImage   Image to compress
 *  @param   scale      Compression ratio
 */
+(NSData*)compressImage:(UIImage *)srcImage Scale:(double)scale;


/**
 *  Purpose: find an image file in the Project resources.
 *  @param   image     Image name     -->> @"test@2x.png" <<--
 */
+(UIImage*)loadImage:(NSString*)image;


/**
 *  @use Image blur processing
 *  @param image Image data
 *  @param blur  Blur value, range [0,1]
 *  @return Blurred image
 */
+(UIImage*)blurImage:(UIImage*)image Blur:(CGFloat)blur;

/**
 *  @use Image blur processing
 *  @param image Image data
 *  @param blur  Blur value, range [0,1]
 *  @param color Background tint
 *  @return Blurred image
 */
+(UIImage*)blurImage:(UIImage*)image Blur:(CGFloat)blur TintColor:(UIColor*)color;

/**
 *  @use Screenshot
 *  @param size     Size
 *  @param view     View to capture
 *  @return Captured image
 */
+(UIImage*)screenshotSize:(CGSize)size OnView:(UIView*)view;


@end
