//
//  DFVideo.h
//  DFUnits
//
//  Created by DFung on 16/1/22.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DFVideo : NSObject

/**
 *  Purpose: get the PreViewImage of an AVI video.
 *  @param   path      File path
 *  @return @{@"IMG" : image Data,
 *            @"SIZE": width and height,
 *            @"TIME": duration}
 */
+(NSDictionary*)previewAVI:(NSString*)path;

/**
 *  Purpose: get the PreViewImage of an AVI video.
 *  @param   data      File data
 *  @return @{@"IMG" : image Data,
 *            @"SIZE": width and height,
 *            @"TIME": duration}
 */
+(NSDictionary *)previewData:(NSData*)data;

/**
 *  Purpose: convert seconds to a time string.
 *  @param  total Number of seconds (60s ==> 00:01:00)
 *  @return @"00:01:00"
 */
+(NSString *)timeTyping:(long)total;

@end
