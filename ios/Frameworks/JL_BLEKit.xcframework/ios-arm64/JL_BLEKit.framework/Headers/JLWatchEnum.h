//
//  JLWatchEnum.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/8/2.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

extern NSString *_Nonnull const  JL_Watch_HeartRate;
extern NSString *_Nonnull const  JL_Watch_AirPressure;
extern NSString *_Nonnull const  JL_Watch_Altitude;
extern NSString *_Nonnull const  JL_Watch_MoveSteps;
extern NSString *_Nonnull const  JL_Watch_Stress;
extern NSString *_Nonnull const  JL_Watch_Oxsaturation;
extern NSString *_Nonnull const  JL_Watch_MaxOxg;
extern NSString *_Nonnull const  JL_Watch_RecTime;
extern NSString *_Nonnull const  JL_Watch_SportMsg;
extern NSString *_Nonnull const  JL_Watch_WatchLog;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_WATCH_LOG_MASK) {
    /// Acceleration
    JL_WATCH_LOG_MASK_Acceleration = 0x80000000 >> 31,
    /// Heart rate and blood oxygen
    JL_WATCH_LOG_MASK_HeartRate_BloodOxy = 0x80000000 >> 30,
};

typedef NS_ENUM(UInt8, JL_WATCH_LOG_TYPE) {
    /// Acceleration returned by the device
    JL_WATCH_LOG_TYPE_Res_Acceleration = 0x00,
    /// Heart rate and blood oxygen returned by the device
    JL_WATCH_LOG_TYPE_Res_HeartRate_BloodOxy = 0x01,
};

/// Sport record marker packet types
typedef NS_ENUM(UInt8, JL_SRMDataType) {
    /// Start packet
    JL_SRM_Start = 0x00,
    /// Basic packet
    JL_SRM_Basic = 0x01,
    /// Pause packet
    JL_SRM_Pause = 0x02,
    /// Per-kilometer pace packet
    JL_SRM_Pace = 0x03,
    /// End packet
    JL_SRM_End = 0xff,
};

// Real-time health data types
typedef NS_ENUM(UInt8, JL_SportDataType) {
    /// Heart rate
    JL_SportDataTypeHeartRate           = 0,
    /// Air pressure
    JL_SportDataTypeAirPressure         = 1,
    /// Altitude
    JL_SportDataTypeAltitude            = 2,
    /// Sport step count
    JL_SportDataTypeMovementSteps       = 3,
    /// Stress
    JL_SportDataTypeStress              = 4,
    /// Blood oxygen saturation
    JL_SportDataTypeOxygenSaturation    = 5,
    /// Training load
    JL_SportDataTypeTrainingLoad        = 6,
    /// VO2 max
    JL_SportDataTypeMaxOxygenUptake     = 7,
    /// Sport recovery time
    JL_SportDataTypeRecoveryTime        = 8,
    /// Sport information
    JL_SportDataTypeSportMessage        = 9,
};

// Sport mode
typedef NS_ENUM(UInt8, JL_SportPattern) {
    JL_SportPatternRun          = 0,    /// Running
    JL_SportPatternClimb        = 1,    /// Mountain climbing
    JL_SportPatternSwim         = 2,    /// Swimming
};

// Sport data format
typedef NS_ENUM(UInt8, JL_SportDataFormat) {
    JL_SportDataFormatBeUint8                 = 1,
    JL_SportDataFormatBeBigendUint16          = 2,
    JL_SportDataFormatBeBigendUint32          = 4,
};

typedef NS_ENUM(UInt8, JL_WATCH_SETTING_MASK) {
    JL_WATCH_SETTING_MASK_READ_INFO         = 0x00,/// App reads device information
    JL_WATCH_SETTING_MASK_SET_INFO          = 0x01,/// Write setting information to the device
    JL_WATCH_SETTING_MASK_RECIVE_INFO       = 0x02,/// Received setting information pushed by the device
};

/// Query and read device information
/// Usage example:
/// To query: sensors, continuous heart rate measurement, fall monitoring
/// the corresponding uint32_t is: 0x0000008A
/// That is, the corresponding Bit positions are: 0000 0000 0000 0000 0000 0000 1000 1010
/// Bit0: reserved (considering whether to use it as a function support bit) ------ 0
/// Bit1: sensor functions
/// Bit2: sedentary reminder
/// Bit3: continuous heart rate measurement
/// Bit4: sport heart rate reminder
/// Bit5: automatic stress detection
/// Bit6: sleep detection
/// Bit7: fall monitoring
/// Bit8: wrist raise monitoring
/// Bit9: personal information
/// Bit10: Bluetooth disconnection reminder
/// Bit11: blood oxygen measurement reminder
/// Bit12: emergency contacts
typedef NS_ENUM(uint32_t, JL_WATCH_SETTING) {
    JL_WATCH_SETTING_SENSOR_FUNC                        = 0x0002,     // Bit1: sensor functions
    JL_WATCH_SETTING_SEDENTARY_REMIND                   = 0x0004,     // Bit2: sedentary reminder
    JL_WATCH_SETTING_CONTINUOUS_HEARTRATE_MEASUREMENT   = 0x0008,     // Bit3: continuous heart rate measurement
    JL_WATCH_SETTING_EXERCISE_HEARTRATE_REMINDER        = 0x0010,     // Bit4: sport heart rate reminder
    JL_WATCH_SETTING_AUTOMATIC_PRESSURE_DETECTION       = 0x0020,     // Bit5: automatic stress detection
    JL_WATCH_SETTING_SLEEP_DETECTION                    = 0x0040,     // Bit6: sleep detection
    JL_WATCH_SETTING_FALL_DETECTION                     = 0x0080,     // Bit7: fall monitoring
    JL_WATCH_SETTING_LIFTWRIST_DETECTION                = 0x0100,     // Bit8: wrist raise monitoring
    JL_WATCH_SETTING_PERSONAL_INFO                      = 0x0200,     // Bit9: personal information
    JL_WATCH_SETTING_BLUETOOTH_DISCONECTED_REMINDER     = 0x0400,     // Bit10: Bluetooth disconnection reminder
    JL_WATCH_SETTING_OXIMETRY                           = 0x0800,     // Bit11: blood oxygen measurement reminder
    JL_WATCH_SETTING_EMERGENCY_CONTACT                  = 0x1000,      // Bit12: emergency contacts
};

/// Sensor function switches
/// /// Usage example:
/// To turn on: pedometer, pedometer recording, blood oxygen, blood oxygen recording, altitude
/// the corresponding uint16_t is: 0x73
/// That is, the corresponding Bit positions are: 0111 0011
/// Bit0: pedometer switch
/// Bit1: pedometer recording switch
/// Bit2: heart rate sensor switch
/// Bit3: heart rate sensor recording switch
/// Bit4: blood oxygen sensor switch
/// Bit5: blood oxygen sensor recording switch
/// Bit6: altitude and air pressure sensor switch
/// Bit7: altitude and air pressure sensor recording switch
typedef NS_ENUM(uint16_t, JL_SENSOR_FUNC_SWITCH) {
    JL_SENSOR_FUNC_SWITCH_PEDOMETER                     = 0x01,     // Bit0: pedometer switch
    JL_SENSOR_FUNC_SWITCH_PEDOMETER_RECORD              = 0x02,     // Bit1: pedometer recording switch
    JL_SENSOR_FUNC_SWITCH_HEARTRATE                     = 0x04,     // Bit2: heart rate sensor switch
    JL_SENSOR_FUNC_SWITCH_HEARTRATE_RECORD              = 0x08,     // Bit3: heart rate sensor recording switch
    JL_SENSOR_FUNC_SWITCH_BLOODOXYGEN                   = 0x10,     // Bit4: blood oxygen sensor switch
    JL_SENSOR_FUNC_SWITCH_BLOODOXYGEN_RECORD            = 0x20,     // Bit5: blood oxygen sensor recording switch
    JL_SENSOR_FUNC_SWITCH_ALTITUDE_AIRPRESSURE          = 0x40,     // Bit6: altitude and air pressure sensor switch
    JL_SENSOR_FUNC_SWITCH_ALTITUDE_AIRPRESSURE_RECORD   = 0x80,     // Bit7: altitude and air pressure sensor recording switch
};

/// Sport status synchronization commands
typedef NS_ENUM(UInt8, JL_WearSyncStatus) {
    /// Read sport information
    JL_WearSyncStatus_ReadInfo              = 0x00,
    /// Start sport
    JL_WearSyncStatus_Start                 = 0x01,
    /// APP ends sport
    JL_WearSyncStatus_EndByApp              = 0x02,
    /// Firmware ends sport
    JL_WearSyncStatus_EndByDevice           = 0x03,
    /// Pause sport
    JL_WearSyncStatus_Pause                 = 0x04,
    /// Resume sport
    JL_WearSyncStatus_Continue              = 0x05,
    /// Request real-time sport data
    JL_WearSyncStatus_RealTimeInfoRequire   = 0x06,
};


/// Sport status
typedef NS_ENUM(UInt8, WatchSportStatus) {
    /// Pause
    WatchSportStatus_Pause  = 0x00,
    /// Exercising
    WatchSportStatus_Motion = 0x01
};

/// Heart rate mode
typedef NS_ENUM(UInt8, WatchHeartRateType) {
    /// Maximum heart rate mode
    WatchHeartRate_Max  = 0x00,
    /// Reserve heart rate mode
    WatchHeartRate_Save = 0x01
};
/// Exercise intensity type
typedef NS_ENUM(UInt8, WatchExerciseIntensityType) {
    /// Non-sport mode
    WatchExercise_Not    = 0x00,
    /// Max heart rate mode: warm-up           Reserve heart rate mode: aerobic base
    WatchExercise_Level1 = 0x01,
    /// Max heart rate mode: fat burning       Reserve heart rate mode: aerobic advanced
    WatchExercise_Level2 = 0x02,
    /// Max heart rate mode: aerobic endurance    Reserve heart rate mode: lactate threshold
    WatchExercise_Level3 = 0x03,
    /// Max heart rate mode: anaerobic endurance    Reserve heart rate mode: anaerobic base
    WatchExercise_Level4 = 0x04,
    /// Max heart rate mode: limit           Reserve heart rate mode: anaerobic advanced
    WatchExercise_Level5 = 0x05
};
/// Sleep type
typedef NS_ENUM(UInt8, WatchSleepType) {
    /// Awake
    WatchSleep_WideAwake         = 0xFF,
    /// Light sleep
    WatchSleep_Light             = 0x01,
    /// Deep sleep
    WatchSleep_Deep              = 0x02,
    /// REM
    WatchSleep_RapidEyeMovement  = 0x03,
    /// Scattered naps
    WatchSleep_SporadicNaps      = 0x04
};


@interface JLWatchEnum : NSObject

/**
 *  Convert the sport data type to the sport data format
 *  @param sportDataType sport data type
 *  @return JL_SportDataFormat sport data format
 */
+ (JL_SportDataFormat)sportDataFormatFromSportDataType:(JL_SportDataType)sportDataType;

@end

NS_ASSUME_NONNULL_END
