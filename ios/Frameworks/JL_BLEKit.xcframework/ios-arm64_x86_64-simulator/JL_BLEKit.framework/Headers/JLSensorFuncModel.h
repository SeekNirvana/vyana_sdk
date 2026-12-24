//
//  JLSensorFuncModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/12.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import "JLwSettingModel.h"
#import "JLWatchEnum.h"

NS_ASSUME_NONNULL_BEGIN


/// Sensor switch settings
@interface JLSensorFuncModel : JLwSettingModel

/// Pedometer switch
@property(nonatomic,assign)BOOL pedometerStatus;
/// Pedometer recording switch
@property(nonatomic,assign)BOOL pedometerRecordStatus;
/// Heart rate sensor switch
@property(nonatomic,assign)BOOL heartRateStatus;
/// Heart rate sensor recording switch
@property(nonatomic,assign)BOOL heartRateRecordStatus;
/// Blood oxygen sensor switch
@property(nonatomic,assign)BOOL bloodOxygenStatus;
/// Blood oxygen sensor recording switch
@property(nonatomic,assign)BOOL bloodOxygenRecordStatus;
/// Altitude and air pressure sensor switch
@property(nonatomic,assign)BOOL AltitudeAirPressureStatus;
/// Altitude and air pressure sensor recording switch
@property(nonatomic,assign)BOOL AltitudeAirPressureRecordStatus;


/// Sensor functions
/// @param status on/off state of the functions
-(void)setFuncBy:(JL_SENSOR_FUNC_SWITCH)status;

/// @param funcByte on/off state of the functions
-(instancetype)initWhthFuncByte:(JL_SENSOR_FUNC_SWITCH)funcByte;

-(instancetype)initWithData:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
