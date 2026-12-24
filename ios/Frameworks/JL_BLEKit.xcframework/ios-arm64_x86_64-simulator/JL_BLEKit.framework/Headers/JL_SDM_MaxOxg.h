//
//  JL_SDM_MaxOxg.h
//  Test
//
//  Created by EzioChan on 2021/4/7.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//

#import "JLSportDataModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface JL_SDM_MaxOxg : JLSportDataModel

@property(nonatomic,assign)int max;

/// VO2 max
/// Process reply data content
/// @param value data content
/// @param submask function flag bits
+(JL_SDM_MaxOxg*)responseData:(NSData *)value subMask:(NSData *)submask;

/// Request content
+(JL_SDM_MaxOxg*)require;


@end

NS_ASSUME_NONNULL_END
