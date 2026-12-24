//
//  JLWristLiftDetectionModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Wrist raise monitoring settings
@interface JLWristLiftDetectionModel : JLwSettingModel
/// Switch
@property(nonatomic,assign)WatchSwitchType status;
/// Reminder mode
@property(nonatomic,assign)WatchRemindType rType;
/// Start time
@property(nonatomic,strong)WatchTimer *start;

/// End time
@property(nonatomic,strong)WatchTimer *end;


-(instancetype)initWithData:(NSData *)data;

/// Build a wrist raise reminder setting object
/// @param type Reminder type
/// @param status switch type
/// @param begin start time
/// @param ed end time
- (instancetype)initWithModel:(WatchRemindType)type Status:(WatchSwitchType )status Begin:(WatchTimer *)begin End:(WatchTimer *)ed;

@end

NS_ASSUME_NONNULL_END
