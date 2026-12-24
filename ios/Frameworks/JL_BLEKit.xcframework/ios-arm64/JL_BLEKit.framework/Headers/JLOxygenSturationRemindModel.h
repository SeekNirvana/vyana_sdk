//
//  JLOxygenSturationRemindModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2022/2/17.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Blood oxygen detection control
@interface JLOxygenSturationRemindModel : JLwSettingModel
/// Switch
@property(nonatomic,assign)BOOL status;
/// Measurement mode
@property(nonatomic,assign)WatchOxygenMsmType rType;


-(instancetype)initWithData:(NSData *)data;

/// Create a new sensor settings object
/// @param type Measurement type
/// @param status on/off state
- (instancetype)initWithModel:(WatchOxygenMsmType)type Status:(BOOL)status;
@end

NS_ASSUME_NONNULL_END
