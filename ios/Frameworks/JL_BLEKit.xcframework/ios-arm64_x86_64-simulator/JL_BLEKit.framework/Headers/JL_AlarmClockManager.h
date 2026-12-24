//
//  JL_AlarmClockManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/12/16.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JLModel_AlarmSetting.h>
#import <JL_BLEKit/RTC_RingInfo.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JLModel_RTC.h>
#import <JL_BLEKit/JLModel_Ring.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_RtcOperate) {
    JL_FlashOperateFlagRead             = 0x00, // Read
    JL_FlashOperateFlagWrite            = 0x01, // Set
};

typedef void(^JL_RTC_ALARM_BK)(NSArray <JLModel_AlarmSetting *>* __nullable array, uint8_t flag);

typedef void(^JL_RTC_GET_ALARM_BK)(NSArray <JLModel_RTC *>* __nullable alarms,NSError * __nullable error);

#pragma mark ---> Alarm ringing and stopping
/// Alarm is ringing
extern NSString *kJL_MANAGER_RTC_RINGING;

/// Alarm stopped ringing
extern NSString *kJL_MANAGER_RTC_RINGSTOP;

// Alarm ringtone preview
extern NSString *kJL_MANAGER_RTC_AUDITION;


/// RTC alarm manager
@interface JL_AlarmClockManager : JL_FunctionBaseManager

/// RTC version
@property (assign,nonatomic) uint8_t             rtcVersion;
/// Whether alarm ring settings are supported
@property (assign,nonatomic) JL_RTCAlarmType     rtcAlarmType;
/// Device current time
@property (strong,nonatomic) JLModel_RTC         *rtcModel;
/// Device alarm array
@property (strong,nonatomic) NSMutableArray<JLModel_RTC *>      *rtcAlarms;
/// Default ringtones
@property (strong,nonatomic) NSMutableArray<JLModel_Ring *>      *rtcDfRings;


/// Query the device alarms
/// - Parameter result: device callback
-(void)cmdRtcGetAlarms:(JL_RTC_GET_ALARM_BK)result;


/// Set/add alarms
/// - Parameters:
///   - array: array of alarm models
///   - result: result callback
-(void)cmdRtcSetArray:(NSArray<JLModel_RTC *>*)array Result:(JL_CMD_RESPOND __nullable)result;


/// Delete alarms
/// - Parameters:
///   - array: array of alarm numbers
///   - result: device reply
-(void)cmdRtcDeleteIndexArray:(NSArray<NSNumber *>*)array Result:(JL_CMD_RESPOND __nullable)result;


/// Stop the alarm sound
/// - Parameter result: device reply
-(void)cmdRtcStopResult:(JL_CMD_RESPOND __nullable)result;


/// Preview the alarm ring
/// - Parameters:
///   - rtc: alarm model
///   - option: start/stop flag
///   - result: device reply
-(void)cmdRtcAudition:(JLModel_RTC *)rtc Option:(BOOL)option result:(JL_CMD_RESPOND __nullable)result;


/// Alarm ring settings
/// @param operate 0x00: read 0x01: set
/// @param index mask (0x01 sets the 1st alarm, 0x03 sets the first and second alarms)
/// @param setting setting options, not needed when reading
/// @param result device reply
-(void)cmdRtcOperate:(JL_RtcOperate)operate
               Index:(uint8_t)index
             Setting:(JLModel_AlarmSetting* __nullable)setting
              Result:(JL_RTC_ALARM_BK __nullable)result;


/// Parse alarm data content
/// @param infoData data content
/// @param ltvVersion LTV version
-(void)parseData:(NSData *)infoData WithLtyType:(uint8_t)ltvVersion;

/// [Alarm information] parsing
/// - Parameters:
///   - data: data to parse
///   - rtcType: RTC type
+(NSMutableArray<JLModel_RTC*> *)makeOutRtc:(NSData*)data RtcType:(uint8_t)rtcType;


/// [Default alarm ringtone] parsing
/// - Parameter data: [default alarm ringtone] data
+(NSMutableArray<JLModel_Ring*> *)makeOutRtcDefaultRing:(NSData *)data;


@end

NS_ASSUME_NONNULL_END
