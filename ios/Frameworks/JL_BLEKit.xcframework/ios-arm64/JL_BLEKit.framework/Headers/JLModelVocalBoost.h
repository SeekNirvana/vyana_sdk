//
//  JLModelVocalBoost.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/9/13.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/JL_BLEKit.h>

NS_ASSUME_NONNULL_BEGIN


@class JLModelVocalBoost;

@protocol JLModelVocalBoostDelegate <NSObject>

-(void)vocalBoostGetInfo:(JLModelVocalBoost *)model;

@end

typedef void(^JLModelVocalBoostBlock)(JLModelVocalBoost *model);


/// TWS vocal boost
@interface JLModelVocalBoost : JLCmdBasic

/// Version number
@property(nonatomic,assign)uint8_t version;

/// Vocal boost:
/// 0x00: turn off vocal boost mode;
/// 0x01: turn on vocal boost mode
@property(nonatomic,assign)uint8_t status;

@property(nonatomic,weak)id<JLModelVocalBoostDelegate> delegate;

/// Get the device vocal boost
/// - Parameter manager: device object
-(void)vocalBoostStatusGet:(JL_ManagerM *)manager Result:(JLModelVocalBoostBlock)block;

/// Set the device vocal boost
/// - Parameters:
///   - manager: device object
///   - status: switch
///     0x00: turn off vocal boost mode;
///     0x01: turn on vocal boost mode
///   - result: callback
-(void)vocalBoostStatusSet:(JL_ManagerM *)manager Status:(uint8_t)status Result:(JL_CMD_RESPOND)result;


@end

NS_ASSUME_NONNULL_END
