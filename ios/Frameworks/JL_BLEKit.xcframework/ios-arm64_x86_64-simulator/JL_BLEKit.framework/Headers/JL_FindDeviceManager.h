//
//  JL_FindDeviceManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/12/17.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN


/// Find device parameters
@interface JLFindDeviceOperation : NSObject

/// Playback way:
///   0. Play all
///   1. Play left side
///   2. Play right side
///   3. Pause all
@property(nonatomic,assign)uint8_t playWay;

/// Timeout duration
/// 0 means no time limit
/// Default time 60
@property(nonatomic,assign)uint16_t timeout;

/// Ringtone operation
/// 0x00: turn off the ringtone
/// 0x01: play the ringtone
@property(nonatomic,assign)uint8_t sound;


@end


/// Find phone parameters
@interface JLFindPhoneModel : NSObject

/// Ringtone operation
/// 0x00: turn off the ringtone
/// 0x01: play the ringtone
@property(nonatomic,assign)uint8_t sound;

/// Timeout duration
/// 0 means no time limit
/// Default time 10
@property(nonatomic,assign)uint16_t timeout;

@end



@protocol JL_FindDeviceDelegate <NSObject>


/// Callback for device finding the phone
/// - Parameter model:JLFindPhoneModel
-(void)findDeviceStartFindMyPhone:(JLFindPhoneModel *)model;

/// Query the current device state
/// This callback requires querying the device state first with cmdFindDeviceCheckStatus
/// - Parameter model: JLFindDeviceOperation
-(void)findDeviceCheckStatus:(JLFindDeviceOperation *)model;

@end

/// Find device class
/// Find device / device finds phone
@interface JL_FindDeviceManager : JL_FunctionBaseManager

#pragma mark ---> Find device
// Notification of the device finding the phone
// Carries the ringing duration 🔔
// dict = @{@"op":@(operation type),@"timeout":@(timeout duration)};
extern NSString *kJL_MANAGER_FIND_PHONE;

// Phone finds device
// Carries whether to stop ringing
// dict = @{@"op":@(operation type),@"timeout":@(timeout duration)};
extern NSString *kJL_MANAGER_FIND_DEVICE;

/// Callback for querying the firmware find device state
/// JLFindDeviceOperation is the callback object
extern NSString *kJL_MANAGER_FIND_DEVICE_STATUS;


typedef void(^JL_FIND_DEVICE_CHECK_RESPOND)(JL_CMDStatus status, JLFindDeviceOperation * _Nullable model);

/// Delegate
@property(nonatomic,weak)id<JL_FindDeviceDelegate> delegate;

// Find device command
// @param isVoice whether to make a sound
// @param timeout timeout duration
// @param isIphone whether the device is finding the phone (by default the phone finds the device)
// @param opDict optional; if TWS is not connected this value is ignored, and the default is play all
// Dictionary key-value description:
// Playback way: 0  play all
//             1  play left side
//             2  play right side
// Playback source player: 0 play on the APP side
//               1 play on the device side
// e.g. play all & APP plays the sound
// opDict: {@"way":@"0",@"player":@"0"}
-(void)cmdFindDevice:(BOOL)isVoice
             timeOut:(uint16_t)timeout
          findIphone:(BOOL)isIphone
           Operation:( NSDictionary * _Nullable )opDict __attribute__((deprecated ( "This method will be replaced with subcommands cmdFindDeviceWith and proxy etc.")));



/// Find device command
/// - Parameter operation: find device object
-(void)cmdFindDeviceWith:(JLFindDeviceOperation *)operation;



/// Query the firmware find device state once
/// - Parameter result: state callback
-(void)cmdFindDeviceCheckStatus:(JL_FIND_DEVICE_CHECK_RESPOND _Nullable)result;


@end

NS_ASSUME_NONNULL_END
