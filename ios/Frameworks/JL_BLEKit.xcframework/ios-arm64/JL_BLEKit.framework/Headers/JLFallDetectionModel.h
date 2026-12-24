//
//  JLFallDetectionModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"

NS_ASSUME_NONNULL_BEGIN

/// Fall detection settings
@interface JLFallDetectionModel : JLwSettingModel
/// Switch
@property(nonatomic,assign)BOOL status;
/// Reminder mode
@property(nonatomic,assign)WatchRemindType rType;
/// Phone number
@property(nonatomic,strong,readonly)NSString *phoneNumber;

-(instancetype)initWithData:(NSData *)data;

/// Build a fall detection settings object
/// @param type Reminder type
/// @param status Switch
/// @param pn Phone number
- (instancetype)initWithModel:(WatchRemindType)type Status:(BOOL)status phoneNumber:(NSString * _Nullable)pn;

@end

NS_ASSUME_NONNULL_END
