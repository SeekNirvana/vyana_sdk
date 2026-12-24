//
//  JLWearable.h
//  Test
//
//  Created by EzioChan on 2021/4/6.
//  Copyright © 2021 Zhuhai Jieli Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JL_RCSP.h"
#import "JL_EntityM.h"
#import "JL_SDM_Header.h"
#import "JL_WatchProtocol.h"
#import "JLWearSync.h"
#import "JLWearSyncCustom.h"

NS_ASSUME_NONNULL_BEGIN

#define JL_RECIVED_DATA     @"JL_RECIVED_DATA"


/// Wearable device basic command control
@interface JLWearable : NSObject

@property(nonatomic,assign,readonly)uint8_t version;
@property(nonatomic,strong)JL_CB_HeartRate      heartRate;
@property(nonatomic,strong)JL_CB_AirPressure    airPressure;
@property(nonatomic,strong)JL_CB_Altitude       alititude;
@property(nonatomic,strong)JL_CB_MoveSteps      moveStep;
@property(nonatomic,strong)JL_CB_Stress         stress;
@property(nonatomic,strong)JL_CB_Oxsaturation   oxStaturation;
@property(nonatomic,strong)JL_CB_TrainLoad      trainLoad;
@property(nonatomic,strong)JL_CB_MaxOxg         maxOxg;
@property(nonatomic,strong)JL_CB_RecTime        rectime;
@property(nonatomic,strong)JL_CB_SportMsg       sportMsg;
@property(nonatomic,strong)JL_CB_WatchLog       logMsg;
@property(nonatomic,strong,readonly)JL_EntityM* responseEntity;

+(instancetype)sharedInstance;

/// Add an object to the protocol
/// @param delegate object
-(void)w_addDelegate:(id<JL_WatchProtocol>)delegate;

/// Remove the protocol of an object
/// @param delegate object
-(void)w_removeDelegate:(id<JL_WatchProtocol>)delegate;

/// Remove the protocols of all objects
-(void)w_removeAll;

/// Request data from the wearable device
/// Usage example:
/**
 JLWearable *w = [JLWearable sharedInstance];
 NSMutableArray *array = [NSMutableArray new];
 [array addObject:[JL_SDM_HeartRate requireRealTime:YES Resting:YES Max:YES]];
 [array addObject:[JL_SDM_Altitude requireRealTime:YES min:NO Max:NO]];
 [array addObject:[JL_SDM_MoveSteps require]];
 w.heartRate = ^(JL_SDM_HeartRate *heartRate) {
    // Heart rate information
 };
 w.alititude = ^(JL_SDM_Altitude *altitude) {
    // Altitude information
 };
 JL_EntityM *entity = [[JL_EntityM alloc] init];
 [w requestSportData:array withEntity:entity];
*/
/// @param reqModels data models, see the JL_SDM_ related types for requests; this is a parent class, and polymorphism is used here to make selective requests
/// @param entity entity of the current device
///
-(void)w_requestSportData:(NSMutableArray<JLSportDataModel *>*)reqModels withEntity:(JL_EntityM *)entity;

/// Private test interface
/// @param data data
/// @param entity current device entity
/// @param opcode operation
-(void)pr_requestSportDataMask:(NSData *)data withEntity:(JL_EntityM *)entity opCode:(uint16_t)opcode;


/// Parse received data
/// @param pkg received data packet
/// @param entity current entity
-(void)w_inputPKG:(JL_PKG*)pkg withEntity:(JL_EntityM *)entity;

/// Push weather to the watch
/// @param weather weather content
/// @param entity service object
/// @param block push callback
-(void)w_syncWeather:(JL_MSG_Weather *)weather withEntity:(JL_EntityM *)entity result:(JL_CB_Status)block;


/**
 Request the log of the device sensors
 Usage example
 [[JLWearable shareInstance] w_transportLog:Log_Acceleration | Log_HeartRate_BloodOxy withEntity:entity];
 */
/// Request the log of the device sensors
/// @param model request type (Log_Acceleration | Log_HeartRate_BloodOxy)
/// @param entity current entity
-(void)w_transportLog:(JL_WATCH_LOG_MASK)model withEntity:(JL_EntityM *)entity;


// MARK: - Device setting commands

/// Query and read device information
/// @param target JL_WATCH_SETTING enum, supports the | operator to set multiple device information types at once
/// @param entity current entity
/// /// To get the result of this method, adopt the corresponding protocol: JL_WatchProtocol, and add the conforming object to this singleton
/// -(void)w_addDelegate:(id<JL_WatchProtocol>)delegate;
-(void)w_InquireDeviceFuncWith:(JL_WATCH_SETTING)target withEntity:(JL_EntityM *)entity;

/// Write setting information to the device
/// @param models function models corresponding to the settings
/// @param entity current entity
/// @param block reply with the setting status
/// Usage example:
/// For example, to set: sensors, sedentary reminder, Bluetooth disconnection reminder
///   NSMutableArray <JLwSettingModel *>* models = [NSMutableArray new];
/// /* Step counting related sensors*/
/// JLSensorFuncModel *model = [[JLSensorFuncModel alloc] initWhthFuncByte:0x0073];//for detailed settings see the related interface
/// [models addObject:model];
/// /* Sedentary settings*/
/// JLSedentaryRmdModel *model1 = [[JLSedentaryRmdModel alloc] initWithModel:s_Shake Status:true];
/// [models addObject:model1];
/// /* Bluetooth disconnection reminder*/
/// JLDisconnectRemindModel *model2 = [[JLDisconnectRemindModel alloc] initWithModel:s_BrightScreen Status:true];
/// [models addObject:model2];
/// [[JLWearable sharedInstance] w_SettingDeviceFuncWith:models withEntity:requestEntity]
/// To get the result of this method, adopt the corresponding protocol: JL_WatchProtocol, and add the conforming object to this singleton
/// -(void)w_addDelegate:(id<JL_WatchProtocol>)delegate;
-(void)w_SettingDeviceFuncWith:(NSArray <JLwSettingModel *> *)models withEntity:(JL_EntityM *)entity result:(JL_CB_Status)block;


@end

NS_ASSUME_NONNULL_END
