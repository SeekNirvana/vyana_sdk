//
//  JL_SDM_OxSaturation.h
//  Test
//
//  Created by EzioChan on 2021/4/7.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//

#import "JLSportDataModel.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JLOxSaturationType) {
    // Current blood oxygen saturation
    JLOxSaturation_nowSta = 0x01,
    // Maximum blood oxygen
    JLOxSaturation_max = 0x01 << 1,
    // Minimum blood oxygen
    JLOxSaturation_min = 0x01 << 2,
    // Single measurement
    JLOxSaturation_single = 0x01 << 3
};

/// Blood oxygen saturation
@interface JL_SDM_OxSaturation : JLSportDataModel

/// Saturation
@property(nonatomic,assign)int staturation;
/// Maximum saturation
@property(nonatomic,assign)uint8_t max;
/// Minimum saturation
@property(nonatomic,assign)uint8_t min;

/// Single-measurement saturation
@property(nonatomic,assign)uint8_t singleStaturation;

/// Whether it is single-measurement data
@property(nonatomic,assign)BOOL isSingle;


/// Blood oxygen saturation
/// Process reply data content
/// @param value data content
/// @param submask function flag bits
+(JL_SDM_OxSaturation*)responseData:(NSData *)value subMask:(NSData *)submask;

/// Request content
+(JL_SDM_OxSaturation*)require;


/// Request blood oxygen concentration
/// @param type type
/// Several types can be requested at once, such as: JLOxSaturation_nowSta | JLOxSaturation_max | JLOxSaturation_min
+(JL_SDM_OxSaturation*)requireByBit:(JLOxSaturationType)type;


@end

NS_ASSUME_NONNULL_END
