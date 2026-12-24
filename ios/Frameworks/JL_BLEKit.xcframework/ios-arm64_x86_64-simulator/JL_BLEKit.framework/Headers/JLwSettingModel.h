//
//  LtvSettingModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>


typedef NS_ENUM(UInt8, WatchSettingFunc) {
    /// Sensor functions
    WatchSettingFunc_SensorFunction = 0x01 ,
    /// Sedentary reminder
    WatchSettingFunc_SedentaryReminder = 0x02,
    /// Continuous heart rate measurement
    WatchSettingFunc_ContinuousHeartRateMeasurement = 0x03,
    /// Exercise heart rate reminder
    WatchSettingFunc_ExerciseHeartRateReminder = 0x04,
    /// Automatic stress detection
    WatchSettingFunc_AutomaticPressureDetection = 0x05,
    /// Sleep detection
    WatchSettingFunc_SleepMonitoring = 0x06,
    /// Fall detection
    WatchSettingFunc_FallDetection = 0x07,
    /// Wrist raise detection
    WatchSettingFunc_WristLiftDetection = 0x08,
    /// Personal information
    WatchSettingFunc_PersonInfo  = 0x09,
    /// Bluetooth disconnection reminder
    WatchSettingFunc_DisconnectReminder = 0xA,
    /// Blood oxygen measurement reminder
    WatchSettingFunc_OxygenSturation = 0x0B,
    /// Emergency contact
    WatchSettingFunc_EmergencyContact = 0x0C
};

/// Reminder mode
typedef NS_ENUM(UInt8, WatchRemindType) {
    /// Screen on
    WatchRemind_BrightScreen = 0x00,
    /// Vibration
    WatchRemind_Shake        = 0x01,
    /// Phone call (raise to wake does not support this alert)
    WatchRemind_Call         = 0x02
};

/// Continuous heart rate measurement mode
typedef NS_ENUM(UInt8, WatchConsequentType) {
    // Smart
    WatchConsequent_Intelligent = 0x00,
    // Real-time
    WatchConsequent_realTime = 0x01
};

/// Continuous blood oxygen measurement mode
typedef NS_ENUM(UInt8,WatchOxygenMsmType){
    // Smart
    WatchOxygenMsm_Intelligent = 0x00,
    // Scheduled
    WatchOxygenMsm_runTime = 0x01
};

/// Monitoring switch type
typedef NS_ENUM(UInt8, WatchSwitchType) {
    /// Off
    WatchSwitchType_Close    = 0x00,
    /// On all day
    WatchSwitchType_AllDay   = 0x01,
    /// Custom time
    WatchSwitchType_Customer = 0x02,
};

@interface WatchTimer : NSObject
/// Hour
@property(nonatomic,assign,readonly)UInt8 hour;
/// Minute
@property(nonatomic,assign,readonly)UInt8 min;

-(instancetype _Nonnull)initWithData:(NSData *_Nonnull)data;

-(instancetype _Nonnull)initWith:(uint8_t)h Min:(uint8_t)m;

@end

NS_ASSUME_NONNULL_BEGIN

@interface JLwSettingModel : NSObject
@property(nonatomic,assign)uint8_t length;
@property(nonatomic,assign)WatchSettingFunc type;
@property(nonatomic,strong)NSData *value;

/// Device UUID
@property(nonatomic,strong)NSString *deviceID;


-(NSData *)beData;



@end

NS_ASSUME_NONNULL_END
