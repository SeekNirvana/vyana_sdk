//
//  JL_SDM_AirPressure.h
//  Test
//
//  Created by EzioChan on 2021/4/6.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//

#import "JLSportDataModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Real-time pressure
@interface JL_SDM_AirPressure : JLSportDataModel
/// Real-time
@property(nonatomic,assign)int realTime;
/// Highest
@property(nonatomic,assign)int max;
/// Lowest
@property(nonatomic,assign)int min;

/// Process reply data content
/// @param value data content
/// @param submask function flag bits
+(JL_SDM_AirPressure*)responseData:(NSData *)value subMask:(NSData *)submask;

/// Request content settings
/// @param rt whether real-time air pressure is needed
/// @param min whether minimum air pressure is needed
/// @param max whether maximum air pressure is needed
+(JL_SDM_AirPressure*)requireRealTime:(BOOL)rt min:(BOOL)min Max:(BOOL)max;



@end

NS_ASSUME_NONNULL_END
