//
//  JLDeviceConfigFuncModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2022/10/31.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//

#import "ECOneToMorePtl.h"

NS_ASSUME_NONNULL_BEGIN

// MARK: - Required functions

/// Required functions
@interface JLDeviceBasicFuncModel : NSObject

/// Supports OTA
@property(nonatomic,assign)BOOL spOTA;

/// Supports resource update
@property(nonatomic,assign)BOOL spSourceUpdate;

/// Supports adding/deleting/querying watch faces
@property(nonatomic,assign)BOOL spDialOperation;

/// Supports watch face switching
@property(nonatomic,assign)BOOL spDialSwitch;

/// Supports watch face preview
@property(nonatomic,assign)BOOL spDialPreview;


-(instancetype)init:(NSData *)data;

@end

// MARK: - System functions
/// System functions
@interface JLDeviceSystemFuncModel : NSObject

/// Supports screen settings
@property(nonatomic,assign)BOOL spScreenSetting;
/// Supports vibration intensity
@property(nonatomic,assign)BOOL spVibrationIntensity;
/// Supports do not disturb mode
@property(nonatomic,assign)BOOL spDoNotDisturb;
/// Supports exercise settings
@property(nonatomic,assign)BOOL spExerciseSettings;
/// Supports disconnection reminder
@property(nonatomic,assign)BOOL spDisconnectReminder;

-(instancetype)init:(NSData *)data;

@end

// MARK: - Function options
/// Function options
@interface JLDeviceExportFuncModel : NSObject
/// Supports frequent contacts
@property(nonatomic,assign)BOOL spTopContacts;
/// Supports music file browsing
@property(nonatomic,assign)BOOL spMusicFileBrows;
/// Music file deletion and transfer
@property(nonatomic,assign)BOOL spMusicFileOp;
/// Supports alarm settings
@property(nonatomic,assign)BOOL spAlarmSettings;
/// Supports information sync
@property(nonatomic,assign)BOOL spSyncInfo;
/// Supports weather sync
@property(nonatomic,assign)BOOL spSyncWeather;
/// Supports find phone/device
@property(nonatomic,assign)BOOL spFindPhoneOrDevice;
/// Ai cloud function
@property(nonatomic,assign)BOOL spAiCloud;
/// Ai watch face
@property(nonatomic,assign)BOOL spAiDial;
/// Platform interface information retrieval
@property(nonatomic,assign)BOOL spOpenInfo;
/// Supports 4G module
@property(nonatomic,assign)BOOL sp4GModel;

/// Supports watch face information extension
@property(nonatomic,assign)BOOL spDialInfoExtend;

-(instancetype)init:(NSData *)data;

@end

// MARK: - Sports and health

/// Watch comprehensive function support
@interface JLHealthFuncComprehensive : NSObject

/// Supports health monitoring
@property(nonatomic,assign)BOOL spHealthMonitor;
/// Supports personal information
@property(nonatomic,assign)BOOL spPersonInfo;
/// Supports sleep detection
@property(nonatomic,assign)BOOL spSleepMonitor;
/// Supports exercise heart rate reminder
@property(nonatomic,assign)BOOL spSportHeartRateRemind;
/// Supports sedentary reminder
@property(nonatomic,assign)BOOL spSedentaryRemind;
/// Supports automatic stress detection
@property(nonatomic,assign)BOOL spStressDetection;
/// Supports fall detection
@property(nonatomic,assign)BOOL spFallDetection;
/// Supports sensor settings
@property(nonatomic,assign)BOOL spSensorSetup;

-(instancetype)init:(NSData *)data;

@end

/// Functions supported by the watch exercise mode
@interface JLHealthFuncSportModel : NSObject
/// Supports exercise records
@property(nonatomic,assign)BOOL spRecord;
/// Supports exercise statistics
@property(nonatomic,assign)BOOL spStatistics;
/// Supports outdoor exercise
@property(nonatomic,assign)BOOL spOutdoor;
/// Supports indoor exercise
@property(nonatomic,assign)BOOL spIndoor;

-(instancetype)init:(NSData *)data;
@end

/// Functions supported by the watch step counting function
@interface JLHealthFuncGSensorModel : NSObject
/// Whether this sensor exists
@property(nonatomic,assign)BOOL spExist;
/// Supports exercise step count
@property(nonatomic,assign)BOOL spStep;

-(instancetype)init:(NSData *)data;

@end


/// Functions supported by the watch heart rate function
@interface JLHealthFuncHeartRateModel : NSObject
/// Whether this sensor exists
@property(nonatomic,assign)BOOL spExist;
/// Supports continuous testing
@property(nonatomic,assign)BOOL spSerialTest;

-(instancetype)init:(NSData *)data;

@end

/// Functions supported by the watch blood oxygen function
@interface JLHealthFuncBloodOxygenModel : NSObject
/// Whether this sensor exists
@property(nonatomic,assign)BOOL spExist;

-(instancetype)init:(NSData *)data;

@end


/// Functions supported by the watch altitude function
@interface JLHealthFuncAltitudeModel : NSObject
/// Whether this sensor exists
@property(nonatomic,assign)BOOL spExist;

-(instancetype)init:(NSData *)data;

@end

/// Functions supported by the watch GPS function
@interface JLHealthFuncGPSModel : NSObject
/// Whether this sensor exists
@property(nonatomic,assign)BOOL spExist;

-(instancetype)init:(NSData *)data;

@end



@interface JLDeviceHealthFuncModel : NSObject

/// Watch comprehensive function support
@property(nonatomic,strong)JLHealthFuncComprehensive *spComprehensive;
/// Functions supported by the watch exercise mode
@property(nonatomic,strong)JLHealthFuncSportModel *spSportModel;
/// Functions supported by the watch step counting function
@property(nonatomic,strong)JLHealthFuncGSensorModel *spGSensor;
/// Functions supported by the watch heart rate function
@property(nonatomic,strong)JLHealthFuncHeartRateModel *spHeartRate;
/// Functions supported by the watch blood oxygen function
@property(nonatomic,strong)JLHealthFuncBloodOxygenModel *spBloodOxygen;
/// Functions supported by the watch altitude function
@property(nonatomic,strong)JLHealthFuncAltitudeModel *spAltitude;
/// Functions supported by the watch GPS function
@property(nonatomic,strong)JLHealthFuncGPSModel *spGPS;

-(instancetype)init:(NSData *)data;

@end

// MARK: - Device configuration information

/// Device configuration information
@interface JLDeviceConfigBasic:NSObject
/// Product flag type
/// 0 - watch
/// 1 - TWS earphones
@property(nonatomic,assign)int deviceType;
/// Version
@property(nonatomic,assign)int version;

/// Data
@property(nonatomic,copy)NSData *basicData;

/// UUID of the device the function configuration belongs to
@property(nonatomic,strong)NSString  * _Nullable mbleIdentifyStr;

-(instancetype)init:(NSData *)data;

@end

// MARK: - Parsing of the watch configuration information data structure

/// Watch configuration information data structure
@interface JLDeviceConfigModel:JLDeviceConfigBasic
/// - Required functions
@property(nonatomic,strong)JLDeviceBasicFuncModel *basicFunc;
/// - System functions
@property(nonatomic,strong)JLDeviceSystemFuncModel *systemFunc;
/// - Function options
@property(nonatomic,strong)JLDeviceExportFuncModel * exportFunc;
/// - Sports and health
@property(nonatomic,strong)JLDeviceHealthFuncModel *healthFunc;

@end

NS_ASSUME_NONNULL_END
