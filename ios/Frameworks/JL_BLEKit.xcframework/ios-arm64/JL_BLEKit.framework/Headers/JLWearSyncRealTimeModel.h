//
//  JLWearSyncRealTimeModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/27.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLWatchEnum.h"

NS_ASSUME_NONNULL_BEGIN


@interface JLWearSyncRealTimeData : NSObject

@property(nonatomic,strong)NSData *basicData;

@end

@interface JLWearSyncRealTimeModel : JLWearSyncRealTimeData

/// Type
@property(nonatomic,assign)UInt8 type;

/// Sport step count
@property(nonatomic,assign)UInt32 sportStep;

/// Sport distance, unit: 0.01 km
@property(nonatomic,assign)UInt16 distance;

/// Sport duration: unit: seconds
@property(nonatomic,assign)UInt32 exerciseTime;

/// Speed, unit 0: 0.01 km/h, (the reciprocal is the pace, unit: seconds/km)
@property(nonatomic,assign)UInt16 speed;

/// Calories, unit: kcal
@property(nonatomic,assign)UInt16 calories;

/// Cadence, unit: steps/minute
@property(nonatomic,assign)UInt16 cadence;

/// Stride length, unit: cm
@property(nonatomic,assign)UInt16 stride;

/// Real-time exercise intensity status
@property(nonatomic,assign)WatchExerciseIntensityType statusType;

/// Real-time sport heart rate
@property(nonatomic,assign)UInt8 heartRate;

+(JLWearSyncRealTimeModel *)initWithData:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
