//
//  JL_WatchProtocolDelegate.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/8/11.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JL_SDM_Header.h"


NS_ASSUME_NONNULL_BEGIN

@protocol JL_WatchProtocol <NSObject>

@optional
/// Device callback for heart rate data
/// @param heartRate Heart rate object
-(void)jlWatchHeartRate:(JL_SDM_HeartRate *)heartRate;

/// Device callback for air pressure data
/// @param airPressure Air pressure object
-(void)jlWatchAirPressure:(JL_SDM_AirPressure *)airPressure;

/// Device callback for altitude data
/// @param alititude Altitude object
-(void)jlWatchAltitude:(JL_SDM_Altitude *)alititude;

/// Device callback for step count data
/// @param moveStep Step count object
-(void)jlWatchMoveSteps:(JL_SDM_MoveSteps *)moveStep;

/// Device callback for stress data
/// @param stress Stress object
-(void)jlWatchStress:(JL_SDM_Stress *)stress;

/// Device callback for blood oxygen saturation data
/// @param oxStaturation Blood oxygen saturation object
-(void)jlWatchOxsaturation:(JL_SDM_OxSaturation*)oxStaturation;

/// Device callback for training load data
/// @param trainLoad Training load object
-(void)jlWatchTrainLoad:(JL_SDM_TrainLoad *)trainLoad;

/// Device callback for VO2 max data
/// @param maxOxg VO2 max object
-(void)jlWatchMaxOxg:(JL_SDM_MaxOxg *)maxOxg;

/// Device callback for exercise recovery time data
/// @param rectime Exercise recovery time object
-(void)jlWatchRecTime:(JL_SDM_RecTime *)rectime;

/// Device callback for exercise data
/// @param sportMsg Exercise data object
-(void)jlWatchSportMessage:(JL_SDM_SportMessage *)sportMsg;


/// Device callback for data that cannot be distinguished
/// @param value Data area, parse the data according to the type
/// @param submask Corresponds to the query parameter, describes the function type and scope
/// @param type Data type
-(void)jlWatchUnDefineData:(NSData *)value subMask:(NSData *)submask Type:(UInt8)type;

/// Device callback for sensor data
/// @param type Data type
/// @param data data content
-(void)jlWatchWatchLog:(JL_WATCH_LOG_TYPE) type with:(NSData *)data;

// MARK: - Health settings callbacks

/// Receive the array returned for all settings
/// @param models JLwSettingModels
-(void)jlWatchSetAllFunc:(NSArray<JLwSettingModel *> *)models;

/// Callback for sensor-related settings
/// @param model Sensor function
-(void)jlWatchSetSensorFunc:(JLSensorFuncModel *)model;

/// Sedentary reminder
/// @param model Sedentary reminder function
-(void)jlWatchSetSedentaryRmd:(JLSedentaryRmdModel *)model;

/// Heart rate measurement function
/// @param model Heart rate module
-(void)jlWatchSetConsequentHeartRate:(JLConsequentHeartRateModel *)model;

/// Exercise heart rate test function
/// @param model Exercise heart rate
-(void)jlWatchSetExerciseHeartRateRemind:(JLExerciseHeartRateRemindModel *)model;

/// Automatic stress test
/// @param model Stress test
-(void)jlWatchSetAutoPressure:(JLAutoPressureModel *)model;

/// Sleep monitoring
/// @param model Sleep
-(void)jlWatchSetSleepMonitor:(JLSleepMonitorModel *)model;

/// Fall monitoring
/// @param model Fall monitoring
-(void)jlWatchSetFallDetectionModel:(JLFallDetectionModel *)model;

/// Wrist raise monitoring
/// @param model Wrist raise monitoring
-(void)jlWatchSetWristLiftDetectionModel:(JLWristLiftDetectionModel *)model;

/// Personal information
/// @param model Personal information
-(void)jlWatchSetPersonInfoModel:(JLPersonInfoModel *)model;

/// Bluetooth disconnection settings
/// @param model Disconnection settings
-(void)jlWatchSetDisconnectRemindModel:(JLDisconnectRemindModel *)model;

/// Emergency contact
/// @param model Emergency contact settings
-(void)jlWatchSetEmergencyContactModel:(JLEmergencyContactModel *)model;

/// Blood oxygen measurement
/// @param model Blood oxygen measurement mode
-(void)jlWatchSetOxygenSturationRemindModel:(JLOxygenSturationRemindModel *)model;

@end

NS_ASSUME_NONNULL_END
