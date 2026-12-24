//
//  JLDisconnectRemindModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Watch Bluetooth disconnection reminder settings
@interface JLDisconnectRemindModel : JLwSettingModel
// Switch
@property(nonatomic,assign)BOOL status;
/// Reminder mode
@property(nonatomic,assign)WatchRemindType rType;

-(instancetype)initWithData:(NSData *)data;

- (instancetype)initWithModel:(WatchRemindType)type Status:(BOOL)status;

@end

NS_ASSUME_NONNULL_END
