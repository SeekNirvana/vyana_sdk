//
//  JLPersonInfoModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Personal information settings
@interface JLPersonInfoModel : JLwSettingModel

/// Height, cm
@property(nonatomic,assign)uint16_t height;
/// Weight, kg
@property(nonatomic,assign)uint16_t weight;
/// Birthday
@property(nonatomic,strong)NSDate *birthDay;
/// Gender
/// Female: 0x00
/// Male: 0x01
@property(nonatomic,assign)uint8_t gender;

-(instancetype)initWith:(NSDate *)birthDay height:(uint16_t)h weight:(uint16_t)w gener:(uint8_t)gender;

-(instancetype)initWithData:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
