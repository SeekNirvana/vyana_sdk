//
//  JLTwsSupportFuncs.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/12/31.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLTwsSupportFuncs : NSObject

/// Whether the ANC function is supported
@property(nonatomic,assign)BOOL isSupportAnc;

/// Whether game mode is supported
@property(nonatomic,assign)BOOL isSupportGameMode;

/// Whether adaptive ANC is supported
@property(nonatomic,assign)BOOL isSupportAutoAnc;

/// Whether smart hands-free is supported
@property(nonatomic,assign)BOOL isSupportSmartPickFree;

/// Whether scene noise reduction is supported
/// scene noise reduction
@property(nonatomic,assign)BOOL isSupportSceneNoiseReduction;

/// Whether wind noise detection is supported
/// Noise detection
@property(nonatomic,assign)BOOL isSupportNoiseDetection;

/// Whether vocal boost mode is supported
/// Vocal Boost Mode
@property(nonatomic,assign)BOOL isSupportVocalBoostMode;

/// Whether the firmware supports the on/off function for connecting two devices at once
/// Does the firmware support the "one drag two" switch function
@property(nonatomic,assign)BOOL isSupportDragWithMore;



-(void)configWithTargetFeature:(NSData *)data;



@end

NS_ASSUME_NONNULL_END
