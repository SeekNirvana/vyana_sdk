//
//  JL_SDM_MoveSteps.h
//  Test
//
//  Created by EzioChan on 2021/4/6.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//

#import "JLSportDataModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Real-time step count
@interface JL_SDM_MoveSteps : JLSportDataModel
/// Real-time step count
@property(nonatomic,assign)NSInteger rtStep;

/// Calories, unit: kcal
@property(nonatomic,assign)NSInteger calories;

/// Distance, unit: 0.01 km
@property(nonatomic,assign)NSInteger distance;
/// Process reply data content
/// @param value data content
/// @param submask function flag bits
+(JL_SDM_MoveSteps*)responseData:(NSData *)value subMask:(NSData *)submask;

/// Selective request content
+(JL_SDM_MoveSteps*)require:(BOOL)rst distance:(BOOL)dts calories:(BOOL)ca;


@end

NS_ASSUME_NONNULL_END
