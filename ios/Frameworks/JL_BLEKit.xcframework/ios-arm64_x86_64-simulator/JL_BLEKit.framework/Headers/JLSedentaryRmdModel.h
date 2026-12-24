//
//  JLSedentaryRmdModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Sedentary reminder
@interface JLSedentaryRmdModel : JLwSettingModel

/// Switch
@property(nonatomic,assign)BOOL status;

/// Reminder mode
@property(nonatomic,assign)WatchRemindType rType;

/// Lunch break do not disturb: off/on (lunch break period is 12:00-14:00)
@property(nonatomic,assign)BOOL doNotDisturb;

/// Start time
@property(nonatomic,strong)WatchTimer *begin;

/// End time
@property(nonatomic,strong)WatchTimer *end;

- (instancetype)initWithData:(NSData *)data;

/// Create a location for setting the sedentary reminder
/// @param type reminder mode
/// @param status Switch
/// @param dnd lunch break do not disturb
/// @param start start time
/// @param ed end time
- (instancetype)initWithModel:(WatchRemindType)type Status:(BOOL)status DoNotDisturb:(BOOL)dnd Begin:(WatchTimer *)start End:(WatchTimer *)ed;

@end

NS_ASSUME_NONNULL_END
