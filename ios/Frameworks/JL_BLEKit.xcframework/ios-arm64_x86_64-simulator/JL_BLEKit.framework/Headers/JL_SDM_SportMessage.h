//
//  JL_SDM_SportMessage.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/4/8.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLSportDataModel.h"
#import "JLWatchEnum.h"
NS_ASSUME_NONNULL_BEGIN

@interface JL_SDM_SportMessage : JLSportDataModel

/// Sport mode
@property(nonatomic,assign)JL_SportPattern sportPattern;
/// Distance, unit: 0.01km
@property(nonatomic,assign)int               distance;
/// Start time
@property(nonatomic,strong)NSDate            *startTime;
/// End time
@property(nonatomic,strong)NSDate            *endTime;
/// Calories, unit: kilocalories Kcal
@property(nonatomic,assign)int               xkcal;
/// Speed. Unit: 0.01 km/h
@property(nonatomic,assign)int               speed;


/// Analyze the returned data
/// @param value subData
/// @param submask submask
+(JL_SDM_SportMessage *)responseData:(NSData *)value subMask:(NSData *)submask;

/// Request the content to get
/// @param m whether to request the mode
/// @param d whether to request the distance
/// @param st whether to request the start time
/// @param et whether to request the end time
/// @param kcal whether to request calories
/// @param sp whether to request the speed
+(JL_SDM_SportMessage *)requireModel:(BOOL)m distance:(BOOL)d start:(BOOL)st end:(BOOL)et kcal:(BOOL)kcal speed:(BOOL)sp;

/// Request all data
+(JL_SDM_SportMessage *)requireAll;



@end

NS_ASSUME_NONNULL_END
