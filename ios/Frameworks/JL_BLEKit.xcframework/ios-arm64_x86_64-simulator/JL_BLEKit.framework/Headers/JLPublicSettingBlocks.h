//
//  JLPublicSettingBlocks.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/12/1.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN

#define PUBLIC_SCREEN_LIGHT             0x0001 // Screen brightness
#define PUBLIC_FLASH_LIGHT              0x0002 // Flashlight
#define PUBLIC_DEVICE_BIND_STATUS       0x0003 // Device binding
#define PUBLIC_FUNC_SOURCE              0x0004 // Function resource usage (color screen case)
#define PUBLIC_FUNC_4G                  0x0005 // 4G function upgrade
#define PUBLIC_TIPS_VOICE               0x0006 // Replace prompt tone
#define PUBLIC_SDK_INFO                 0x0008 // SDK information

@class JLPublicBindDeviceModel;
@class JLPublicSourceInfoModel;
@class JLPublic4GModel;
@class JLPublicSDKInfoModel;

/// Screen brightness callback
typedef void(^JLPSScreenLightCbk)(JL_CMDStatus status,uint8_t value);

/// Flashlight switch
typedef void(^JLPSFlashLightCbk)(JL_CMDStatus status,BOOL isOn);

/// Binding status
typedef void(^JLPSBindStatusCbk)(JL_CMDStatus status,JLPublicBindDeviceModel *_Nullable model);
/// Color screen case resources
typedef void (^JLPSSourceInfoCbk)(JL_CMDStatus status,JLPublicSourceInfoModel *_Nullable model);

/// 4G module upgrade callback
typedef void (^JLPSSource4GCbk)(JL_CMDStatus status,JLPublic4GModel *_Nullable model);

/// Prompt tone replacement callback
typedef void(^JLPSTipsVoiceRpCbk)(JL_CMDStatus status,uint8_t op);

/// Device SDK information callback
typedef void(^JLPSSDKInfoCbk)(JL_CMDStatus status,JLPublicSDKInfoModel *_Nullable model);

// MARK: - Bound device status (color screen case)
/// Bound device status
@interface JLPublicBindDeviceModel : NSObject

/// Device type
/// 1 earphones
/// 2 charging case
@property(nonatomic,assign)uint8_t type;

/// Classic Bluetooth address
/// If classic Bluetooth is not supported, this value is 0
@property(nonatomic,copy)NSString *edrAddr;

/// ble Bluetooth address
/// If ble Bluetooth is not supported, this value is 0
@property(nonatomic,copy)NSString *bleAddr;

/// Connection status
/// 0 not connected
/// 1 connected
/// 2 reconnecting
/// 0xff cannot connect
@property(nonatomic,assign)uint8_t status;

/// Connection method
/// 0 BLE
/// 1 SPP 
@property(nonatomic,assign)uint8_t way;

+(JLPublicBindDeviceModel *)initData:(NSData *)data;
@end

// MARK: - Resource information for public settings (color screen case)
/// Resource information for public settings
@interface JLPublicSourceInfoModel:NSObject

/// Function code
/// 0x01 screen saver
/// 0x02 boot animation
/// 0x03 wallpaper
@property(nonatomic,assign)uint8_t type;

/// Storage handle
@property(nonatomic,copy)NSData *fileHandle;

/// File cluster number
/// Set the current field to 0 when setting
@property(nonatomic,assign)uint32_t cluster;

/// File content CRC
/// The current field is 0 when setting
@property(nonatomic,assign)uint16_t crc;

/// File path data
@property(nonatomic,strong)NSString *filePath;

-(NSData *)beData;

+(JLPublicSourceInfoModel *)initData:(NSData *)data;

@end

// MARK: - 4G module basic information

/// 4G module basic information
@interface JLPublic4GModel:NSObject

/// Vendor information
/// 0x01: UNISOC
/// 0x02: Guixin Technology
@property(nonatomic,assign)uint8_t vendor;

/// Forced upgrade flag
/// 0x00: not forced
/// 0x01: forced upgrade
@property(nonatomic,assign)uint8_t updateStatus;

/// Version
@property(nonatomic,copy)NSString *version;

/// Wait time for starting OTA
@property(nonatomic,assign)NSTimeInterval startOtaMaxTimeout;

/// Wait time for ending OTA
@property(nonatomic,assign)NSTimeInterval endOtaMaxTimeout;


+(JLPublic4GModel *)initData:(NSData *)data;

@end

// MARK: - Prompt tone replacement parameters
@interface JLPublicTipsVoiceRpInfo : NSObject

/// Target storage handle
/// This must be obtained from JLModel_Device
/// JLModelCardInfo    *cardInfo;
@property(nonatomic,copy)NSData *devHandle;

/// Name of the file sent
@property(nonatomic,strong)NSString *fileName;

/// Content of the file sent
@property(nonatomic,copy)NSData *sendData;

-(NSData *)createData;

@end

// MARK: - Device SDK information

/// Device SDK information
@interface JLPublicSDKInfoModel : NSObject

/// Project ID
/// 0x0001 charging case
@property(nonatomic,assign)uint16_t projectId;

/// Product ID
/// 0x0001 color screen case
@property(nonatomic,assign)uint16_t productId;

/// Chip ID
/// 0x0001 AC701N
/// 0x0002 AC707N
@property(nonatomic,assign)uint16_t chipId;

/// Initialize
/// - Parameter data: data
+ (JLPublicSDKInfoModel *)initData:(NSData *)data;

@end
NS_ASSUME_NONNULL_END
