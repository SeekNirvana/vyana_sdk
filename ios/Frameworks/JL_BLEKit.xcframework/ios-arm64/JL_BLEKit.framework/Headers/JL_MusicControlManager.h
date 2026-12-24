//
//  JL_MusicControlManager.h
//  JL_BLEKit
//
//  Created by Li Fang on 2021/12/20.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_Tools.h>


NS_ASSUME_NONNULL_BEGIN

__attribute__((deprecated("Deprecated, please use the JLDevPlayerCtrl class")))

@interface JL_MusicControlManager  : JL_FunctionBaseManager


#pragma mark ---> Set playback mode
/**
 @param mode mode
 0x01: repeat all; 0x02: repeat device; 0x03: repeat single track; 0x04: shuffle; 0x05: repeat folder
 */
-(void)cmdSetSystemPlayMode:(JL_MusicMode)mode __attribute__((deprecated("cmdSetPlayMode: deprecated")));

#pragma mark ---> Fast forward and rewind
/**
 @param cmd fast forward or rewind enum
 @param sec time
 @param result returned result
 */
-(void)cmdFastPlay:(JL_FCmdMusic)cmd
            Second:(uint16_t)sec
            Result:(JL_CMD_RESPOND __nullable)result __attribute__((deprecated("cmdFastPlay: deprecated, use the method in the JLDevPlayerCtrl class instead")));

@end

NS_ASSUME_NONNULL_END
