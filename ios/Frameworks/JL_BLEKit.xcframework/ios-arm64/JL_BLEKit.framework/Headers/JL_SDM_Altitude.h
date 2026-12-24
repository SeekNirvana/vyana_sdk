//
//  JL_SDM_Altitude.h
//  Test
//
//  Created by EzioChan on 2021/4/6.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//

#import "JLSportDataModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Altitude related
@interface JL_SDM_Altitude : JLSportDataModel

/// Maximum
@property(nonatomic,assign)float max;
/// Minimum
@property(nonatomic,assign)float min;
/// Real-time
@property(nonatomic,assign)float realTime;

/// Process reply data content
/// @param value data content
/// @param submask function flag bits
+(JL_SDM_Altitude*)responseData:(NSData *)value subMask:(NSData *)submask;

/// Request altitude content settings
/// @param rt whether real-time altitude is needed
/// @param min whether minimum altitude is needed
/// @param max whether maximum altitude is needed
+(JL_SDM_Altitude*)requireRealTime:(BOOL)rt min:(BOOL)min Max:(BOOL)max;



@end

NS_ASSUME_NONNULL_END
