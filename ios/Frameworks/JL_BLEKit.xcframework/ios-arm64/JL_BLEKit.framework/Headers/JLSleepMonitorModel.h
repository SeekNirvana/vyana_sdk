//
//  JLSleepMonitorModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Sleep monitoring settings
@interface JLSleepMonitorModel : JLwSettingModel
/// Switch type
@property(nonatomic,assign)WatchSwitchType status;
/// Start time
@property(nonatomic,strong)WatchTimer *start;
/// End time
@property(nonatomic,strong)WatchTimer *end;

-(instancetype)initWithData:(NSData *)data;

/// Build a sleep monitoring setting
/// @param status status switch
/// @param begin start time
/// @param end end time
-(instancetype)initWithSwitchStatus:(WatchSwitchType)status Begin:(WatchTimer *)begin End:(WatchTimer *)end;


@end

NS_ASSUME_NONNULL_END
