//
//  JLDeviceConfigTws.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/1/23.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JLDeviceConfigFuncModel.h>

NS_ASSUME_NONNULL_BEGIN

/// TWS device configuration
@interface JLDeviceConfigTws : JLDeviceConfigBasic

/// Whether replacing prompt tones is supported
@property(nonatomic, assign)BOOL isSupportReplaceTipsVoice;

/// Whether voice translation is supported
/// Voice translation
@property(nonatomic,assign,readonly)BOOL isSupportTranslate;

/// Whether A2DP is used for playback
/// Translation earphone function extension
/// is use A2DP to play
@property(nonatomic,assign,readonly)BOOL isUseA2DP;

@end

NS_ASSUME_NONNULL_END
