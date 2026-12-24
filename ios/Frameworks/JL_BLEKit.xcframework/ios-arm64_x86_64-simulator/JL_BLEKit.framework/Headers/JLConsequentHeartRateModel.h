//
//  JLConsequentHeartRateModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Heart rate sensor settings for measurement
@interface JLConsequentHeartRateModel : JLwSettingModel
/// Switch
@property(nonatomic,assign)BOOL status;
/// Measurement mode
@property(nonatomic,assign)WatchConsequentType rType;

/// Upper heart rate limit
@property(nonatomic,assign)UInt8    maxHeartRate;

/// Lower heart rate limit
@property(nonatomic,assign)UInt8    minHeartRate;

/// Whether the upper and lower heart rate range is included
@property(nonatomic,assign)BOOL hasRange;

-(instancetype)initWithData:(NSData *)data;

/// Create a new sensor settings object
/// @param type Measurement type
/// @param status On/off status
- (instancetype)initWithModel:(WatchConsequentType)type Status:(BOOL)status;

/// Create a new sensor settings object
/// With upper and lower heart rate limits
/// @param type Measurement type
/// @param status Switch status
/// @param min Lower heart rate limit
/// @param max Upper heart rate limit
- (instancetype)initWithModel:(WatchConsequentType)type Status:(BOOL)status Min:(UInt8) min Max:(UInt8)max;
@end

NS_ASSUME_NONNULL_END
