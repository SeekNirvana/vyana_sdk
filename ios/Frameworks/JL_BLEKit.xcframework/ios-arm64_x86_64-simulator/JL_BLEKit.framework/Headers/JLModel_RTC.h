//
//  JLModel_RTC.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/RTC_RingInfo.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLModel_RTC : NSObject

/// Year
@property (assign,nonatomic) uint16_t       rtcYear;

/// Month
@property (assign,nonatomic) uint8_t        rtcMonth;

/// Day
@property (assign,nonatomic) uint8_t        rtcDay;

/// Hour
@property (assign,nonatomic) uint8_t        rtcHour;

/// Minute
@property (assign,nonatomic) uint8_t        rtcMin;

/// Second
@property (assign,nonatomic) uint8_t        rtcSec;

/// RTC enable
@property (assign,nonatomic) BOOL           rtcEnable;

/// RTC repeat mode
/// mode: when the value is 0, it rings only once
/// bit0: every day
/// bit1: Monday
/// bit2: Tuesday
/// bit3: Wednesday
/// bit4: Thursday
/// bit5: Friday
/// bit6: Saturday
/// bit7: Sunday
@property (assign,nonatomic) uint8_t        rtcMode;


/// RTC index
@property (assign,nonatomic) uint8_t        rtcIndex;

/// Name
@property (copy  ,nonatomic) NSString       *rtcName;

/// Custom alarm ring content
/// This content comes from the handle and cluster number obtained by browsing the device music
@property (strong,nonatomic) RTC_RingInfo   *ringInfo;

/// Alarm ring data
@property (strong,nonatomic) NSData         *RingData;
@end

NS_ASSUME_NONNULL_END
