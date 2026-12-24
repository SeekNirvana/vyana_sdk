//
//  JLModel_AlarmSetting.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLModel_AlarmSetting : NSObject
@property(assign,nonatomic)uint8_t index;       // Alarm index
@property(assign,nonatomic)uint8_t isCount;     // Whether [alarm ring count] can be set
@property(assign,nonatomic)uint8_t count;       // Alarm ring count
@property(assign,nonatomic)uint8_t isInterval;  // Whether [time interval] can be set
@property(assign,nonatomic)uint8_t interval;    // Time interval
@property(assign,nonatomic)uint8_t isTime;      // Whether [time length] can be set
@property(assign,nonatomic)uint8_t time;        // Time length
-(NSData*)dataModel;
@end

NS_ASSUME_NONNULL_END
