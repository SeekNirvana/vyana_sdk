//
//  JLPublicSetting.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/12/1.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLPublicSettingBlocks.h"


NS_ASSUME_NONNULL_BEGIN
@class JL_ManagerM;

/// Public set/notify/read interaction 0x33 callback protocol
@protocol JLPublicSettingProtocol <NSObject>
@optional

/// Screen brightness setting callback/notification
/// - Parameters:
///   - manager: device
///   - light: brightness
-(void)publicSettingScreenLight:(JL_ManagerM *)manager Value:(uint8_t)light;

/// Flashlight setting callback/notification
/// - Parameters:
///   - manager: device
///   - isOn: whether it is on
-(void)publicSettingFlashLight:(JL_ManagerM *)manager Value:(BOOL)isOn;

/// Device binding status callback/notification
/// - Parameters:
///   - manager: device
///   - model: binding information
-(void)publicSettingBindStatus:(JL_ManagerM *)manager Model:(JLPublicBindDeviceModel *)model;

/// Function resource usage notification/callback
/// - Parameters:
///   - manager: device
///   - model: resource information
-(void)publicSettingFuncSource:(JL_ManagerM *)manager Model:(JLPublicSourceInfoModel *)model;

/// Function resource usage notification/callback
/// - Parameters:
///   - manager: device
///   - model: 
///     0x00 end
///     0x01 start pushing
-(void)publicSettingReplaceTipsVoiceStatus:(JL_ManagerM *)manager Model:(uint8_t )model Reason:(NSError *_Nullable)err;

///
/// - Parameters:
///   - manager: device
///   - mode: device SDK information
-(void)publicSettingDeviceSDKMessage:(JL_ManagerM *)manager Mode:(JLPublicSDKInfoModel *_Nullable)mode;

@end


/// Public set/notify/read interaction 0x33
@interface JLPublicSetting : NSObject

/// Delegate
@property(nonatomic,assign)id<JLPublicSettingProtocol> delegate;

/// Read the current screen brightness of the device
/// - Parameters:
///   - manager: device
///   - block: callback
-(void)cmdScreenLightGet:(JL_ManagerM *)manager result:(JLPSScreenLightCbk)block;

/// Set the screen brightness of the device
/// - Parameters:
///   - manager: device
///   - value: brightness value 0~100
///   - block: callback
-(void)cmdScreenLightSet:(JL_ManagerM *)manager  Value:(uint8_t)value result:(JLPSScreenLightCbk)block;

/// Read the flashlight switch
/// - Parameters:
///   - manager: device
///   - block: callback
-(void)cmdFlashLightGet:(JL_ManagerM *)manager result:(JLPSFlashLightCbk)block;

/// Set the flashlight switch
/// - Parameters:
///   - manager: device
///   - isOn: switch
///   - block: callback
-(void)cmdFlashLightSet:(JL_ManagerM *)manager  Status:(BOOL)isOn result:(JLPSFlashLightCbk)block;


/// Get the bound device status
/// - Parameters:
///   - manager: device
///   - block: callback
-(void)cmdDeviceBindStatusGet:(JL_ManagerM *)manager result:(JLPSBindStatusCbk)block;


/// Get the function resource usage settings (color screen case)
/// - Parameters:
///   - manager: device
///   - funcType: function code
///   0x01 screen saver
///   0x02 boot animation
///   0x03 wallpaper
///   - block: callback
-(void)cmdDeviceFuncUsedSourceGet:(JL_ManagerM *)manager Type:(uint8_t)funcType result:(JLPSSourceInfoCbk)block;

/// Set the function resource usage (color screen case)
/// - Parameters:
///   - manager: device
///   - info: settings content object
///   - block: callback
-(void)cmdDeviceFuncUseSourceSet:(JL_ManagerM *)manager Info:(JLPublicSourceInfoModel *)info result:(JLPSSourceInfoCbk)block;


/// Start replacing the prompt tone
/// - Parameters:
///   - manager: device
///   - info: prompt tone package tone.cfg information
///   - block: status callback
-(void)cmdDeviceReplaceTipsVoiceStart:(JL_ManagerM *)manager  Info:(JLPublicTipsVoiceRpInfo *)info result:(JLPSTipsVoiceRpCbk)block;


/// Get the device SDK information
/// - Parameters:
///   - manager: device
///   - block: callback
-(void)cmdDeviceGetDeviceSDKInfo:(JL_ManagerM *)manager result:(JLPSSDKInfoCbk)block;

@end

NS_ASSUME_NONNULL_END
