//
//  JLExerciseHeartRateRemindModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"
#import "JLWatchEnum.h"
NS_ASSUME_NONNULL_BEGIN

/// Exercise heart rate reminder settings
@interface JLExerciseHeartRateRemindModel : JLwSettingModel
/// Switch
@property(nonatomic,assign)BOOL status;
/// Upper heart rate limit 0~255
@property(nonatomic,assign)uint8_t maxRate;

/// Heart rate zone division method:
///  0x00: percentage of maximum heart rate
///  0x01: percentage of stored heart rate
@property(nonatomic,assign)WatchHeartRateType way;

-(instancetype)initWithWay:(WatchHeartRateType)way maxRate:(uint8_t)max switchStatus:(BOOL)status;

-(instancetype)initWithData:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
