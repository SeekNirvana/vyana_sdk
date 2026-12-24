//
//  JL_SDM_HeartBeat.h
//  Test
//
//  Created by EzioChan on 2021/4/6.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//
/*
 * This is a Sport Data Model object
 */
/// Heart rate model
#import "JLSportDataModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Heart rate related content
@interface JL_SDM_HeartRate : JLSportDataModel
/// Real-time heart rate
@property(nonatomic,assign)uint8_t realTime;
/// Resting heart rate
@property(nonatomic,assign)uint8_t resting;
/// Maximum heart rate
@property(nonatomic,assign)uint8_t max;

/// Single-measurement heart rate
@property(nonatomic,assign)uint8_t singleRate;

/// Whether it is single-measurement data
@property(nonatomic,assign)BOOL isSingle;

/// Process reply data content
/// @param value data content
/// @param submask function flag bits
+(JL_SDM_HeartRate*)responseData:(NSData *)value subMask:(NSData *)submask;

/// Request heart rate content settings
/// @param rt whether real-time heart rate is needed
/// @param rting whether resting heart rate is needed
/// @param max whether maximum heart rate is needed
+(JL_SDM_HeartRate*)requireRealTime:(BOOL)rt Resting:(BOOL)rting Max:(BOOL)max;

/// Single measurement
+(JL_SDM_HeartRate*)requireSingle;



@end

NS_ASSUME_NONNULL_END
