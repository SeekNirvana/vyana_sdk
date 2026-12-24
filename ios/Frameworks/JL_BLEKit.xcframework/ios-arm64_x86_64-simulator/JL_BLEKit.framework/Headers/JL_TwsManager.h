//
//  JL_TwsManager.h
//  JL_BLEKit
//
//  Created by Ling Xuanfeng on 2021/12/17.
//  Modify by EzioChan on 2023/08/18
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_Tools.h>
#import <JL_BLEKit/JLModel_ANC.h>
#import <JL_BLEKit/JLTwsSupportFuncs.h>

NS_ASSUME_NONNULL_BEGIN

// MARK: - Earbud battery
/// Earbud battery level
/// TWS earphones Electricity
@interface TwsElectricity:NSObject
/// Left earbud charging
@property(nonatomic,assign) BOOL isChargingLeft;

/// Right earbud charging
@property(nonatomic,assign) BOOL isChargingRight;

/// Charging case is charging
@property(nonatomic,assign) BOOL isChargingCenter;

/// Left earbud battery level
@property(nonatomic,assign) int powerLeft;

/// Right earbud battery level
@property(nonatomic,assign) int powerRight;

/// Charging case battery level
@property(nonatomic,assign) int powerCenter;

@end



// MARK: - TWS control class
/// TWS manager
@interface JL_TwsManager : JL_FunctionBaseManager

/// Extended feature support
@property(nonatomic,strong,readonly)JLTwsSupportFuncs *supports;

/// Earbud battery level
///TWS earphones Electricity
@property (nonatomic,strong)TwsElectricity *electricity;

/// Device name
@property (nonatomic,strong)NSString *edrName;

/// Button function settings
@property (nonatomic,strong)NSArray *keySettings;

/// Light scene type
@property (nonatomic,assign)int ledScen;

/// Light effect type
@property (nonatomic,assign)int ledEffect;

/// Device microphone channel
/// If empty or 0, this feature is considered unsupported
/// 1: Switch automatically
/// 2: Always left earbud
/// 3: Always right earbud
@property (nonatomic,assign)int micMode;

/// Work mode
/// If empty or 0, this feature is considered unsupported
/// 1: Normal mode
/// 2: Game mode
@property (nonatomic,assign)int workMode;

/// Vendor ID
@property (nonatomic,assign)uint16_t vid;

/// Vendor ID
@property (nonatomic,assign)uint16_t uid;

/// Product ID
@property (nonatomic,assign)uint16_t pid;

/// Connection duration
@property (nonatomic,assign)uint32_t linkTime;

/// In-ear detection
/// 0 -- This feature is not supported
/// 1 -- Off
/// 2 -- On
@property (nonatomic,assign)uint8_t earEntryDection;

/// Device language type
/// zh -- Chinese
/// en -- English
@property (nonatomic,strong)NSString *deviceLanguage;

/// ANC mode array
@property (nonatomic,strong)NSArray *ancModels;

/// HeadSetInfoDict
/// Earbud information dictionary
/// This value is updated when the app receives information returned by the device
/// This value changes often and is not suitable as the only basis for decisions; some values may easily fail to be obtained
@property (nonatomic,strong)NSDictionary *_Nullable headSetInfoDict;


/// Dual-device connection switch state
@property(nonatomic,readonly,assign)BOOL dragWithMore;



/// Set device name
/// - Parameter name: Set the EDR name of the TWS device
-(void)cmdHeadsetEdrName:(NSData*)name;

#pragma mark ---> Button settings (TWS)
typedef NS_ENUM(UInt8, JL_HeadsetButtonSettingKey) {
    JL_HeadsetButtonSettingKeyOnlyLeftEar      = 0x01,     // Left earbud
    JL_HeadsetButtonSettingKeyOnlyRightEar     = 0x02,     // Right earbud
};
typedef NS_ENUM(UInt8, JL_HeadsetButtonSettingAction) {
    JL_HeadsetButtonSettingActionClick            = 0x01,     // Single tap
    JL_HeadsetButtonSettingActionDoubleClick      = 0x02,     // Double tap
};
typedef NS_ENUM(UInt8, JL_HeadsetButtonSettingFunction) {
    JL_HeadsetButtonSettingFunctionNone            = 0x00,     // No action
    JL_HeadsetButtonSettingFunctionBoot            = 0x01,     // Power on
    JL_HeadsetButtonSettingFunctionTurnOff         = 0x02,     // Power off
    JL_HeadsetButtonSettingFunctionPlayPrevious    = 0x03,     // Previous track
    JL_HeadsetButtonSettingFunctionPlayNext        = 0x04,     // Next track
    JL_HeadsetButtonSettingFunctionPlayOrPause     = 0x05,     // Play/pause
    JL_HeadsetButtonSettingFunctionAnswerOrHangup  = 0x06,     // Answer/hang up
    JL_HeadsetButtonSettingFunctionReject          = 0x07,     // Reject call
    JL_HeadsetButtonSettingFunctionTakePhoto       = 0x08,     // Take photo
};
/**
 @param key Left earbud 0x01 Right earbud 0x02
 @param act Single tap 0x01 Double tap 0x02
 @param fuc 0x00    No action
            0x01    Power on
            0x02    Power off
            0x03    Previous track
            0x04    Next track
            0x05    Play/pause
            0x06    Answer/hang up
            0x07    Reject call
            0x08    Take photo
 */
-(void)cmdHeadsetKeySettingKey:(uint8_t)key
                        Action:(uint8_t)act
                      Function:(uint8_t)fuc;

#pragma mark ---> LED settings (TWS)

typedef NS_ENUM(UInt8, JL_HeadsetScene) {
    JL_HeadsetSceneNotPaired                  = 0x01,     // Not paired
    JL_HeadsetSceneDisConnected               = 0x02,     // Not connected
    JL_HeadsetSceneConnected                  = 0x03,     // Connected
    JL_HeadsetScenePlayDeviceMusic            = 0x04,     // Playing device music
    JL_HeadsetScenePauseDeviceMusic           = 0x05,     // Device music paused
    JL_HeadsetScenePlayExternalAudioSource    = 0x06,     // External audio source playing
    JL_HeadsetScenePauseExternalAudioSource   = 0x07,     // External audio source paused
};
typedef NS_ENUM(UInt8, JL_HeadsetLedEffect) {
    JL_HeadsetLedEffectAllClose                  = 0x00,     // All off
    JL_HeadsetLedEffectRedLightOn                = 0x01,     // Red light steady on
    JL_HeadsetLedEffectBlueLightOn               = 0x02,     // Blue light steady on
    JL_HeadsetLedEffectRedLightBreathing         = 0x03,     // Red light breathing
    JL_HeadsetLedEffectBlueLightBreathing        = 0x04,     // Blue light breathing
    JL_HeadsetLedEffectRedBlueLightQuickFlash    = 0x05,     // Red and blue alternate fast flashing
    JL_HeadsetLedEffectRedBlueLightSlowFlash     = 0x06,     // Red and blue alternate slow flashing
};
/**
 @param scene  0x01   Not paired
              0x02    Not connected
              0x03    Connected
              0x04:   Playing device music
              0x05: Device music paused
              0x06: External audio source playing
              0x07: External audio source paused
 @param effect  0x00    All off
               0x01    Red light steady on
               0x02    Blue light steady on
               0x03    Red light breathing
               0x04    Blue light breathing
               0x05    Red and blue alternate fast flashing
               0x06    Red and blue alternate slow flashing
 */
-(void)cmdHeadsetLedSettingScene:(uint8_t)scene
                          Effect:(uint8_t)effect;

#pragma mark ---> MIC settings (earbuds)
typedef NS_ENUM(UInt8, JL_HeadsetMicSettingMode) {
    JL_HeadsetMicSettingModeOnlyLeftEar      = 0x00,     // Left earbud only
    JL_HeadsetMicSettingModeOnlyRightEar     = 0x01,     // Right earbud only
    JL_HeadsetMicSettingModeAutomatic        = 0x02,     // Select automatically
};
/**
 @param mode JL_HeadsetMicSettingMode
 */
-(void)cmdHeadsetMicSettingMode:(JL_HeadsetMicSettingMode)mode
                         Result:(JL_CMD_RESPOND __nullable)result;

#pragma mark ---> Work mode (earbuds)
typedef NS_ENUM(UInt8, JL_HeadsetWorkingMode) {
    JL_HeadsetWorkingModeNormal      = 0x01,     // Normal mode
    JL_HeadsetWorkingModeGame        = 0x02,     // Game mode
};
/**
 @param mode 1: Normal mode
        2: Game mode
 */
-(void)cmdHeadsetWorkSettingMode:(uint8_t)mode;

#pragma mark ---> Sync timestamp (earbuds)
/**
 @param date  Current system time
*/
-(void)cmdHeadsetTimeSetting:(NSDate*)date;

#pragma mark ---> Get device information (earbuds)
typedef void(^JL_HEADSET_BK)(NSDictionary* __nullable dict);
typedef NS_ENUM(uint32_t, JL_HeadsetAdviceFlag) {
    JL_HeadsetAdviceFlagGetElectricity              = 1,            // Get earbud battery level
    JL_HeadsetAdviceFlagEdrName                     = 1 << 1,       // Edr name
    JL_HeadsetAdviceFlagButtonFunction              = 1 << 2,       // Button functions
    JL_HeadsetAdviceFlagLedStatus                   = 1 << 3,       // LED display state
    JL_HeadsetAdviceFlagMicMode                     = 1 << 4,       // MIC mode
    JL_HeadsetAdviceFlagWorkMode                    = 1 << 5,       // Work mode
    JL_HeadsetAdviceFlagProductInfo                 = 1 << 6,       // Product information
    JL_HeadsetAdviceFlagConnectingTime              = 1 << 7,       // Connection time
    JL_HeadsetAdviceFlagEarDetection                = 1 << 8,       // In-ear detection
    JL_HeadsetAdviceFlagLanguage                    = 1 << 9,       // Language type
    JL_HeadsetAdviceFlagAll                         = 0xFFFFFFFF    // All
};
/**
 @param flag  BIT0    Get earbud battery level, 3-byte format, see the advertising packet format
             BIT1    Edr name
             BIT2    Button functions
             BIT3    LED display state
             BIT4    MIC mode
             BIT5    Work mode
             BIT6    Product information
             BIT7    Connection time
             BIT8    In-ear detection
             BIT9    Language type
 @param result Returned dictionary:
                @"ISCHARGING_L"
                @"ISCHARGING_R"
                @"ISCHARGING_C"
                @"POWER_L"
                @"POWER_R"
                @"POWER_C"
                @"EDR_NAME"
                @"KEY_LR"
                @"KEY_ACTION"
                @"KEY_FUNCTION"
                @"LED_SCENE"
                @"LED_EFFECT"
                @"MIC_MODE"
                @"WORK_MODE"
                @"UID"
                @"UID"
                @"PID"
                @"LINK_TIME"
                @""IN_EAR_TEST"
                @"DEVICE_LANGUAGE"
                @"KEY_ANC_MODE"    ANC mode array
 */
-(void)cmdHeadsetGetAdvFlag:(JL_HeadsetAdviceFlag)flag
                     Result:(JL_HEADSET_BK __nullable)result;

#pragma mark ---> Device advertising notification (earbuds)
/**
    @{@"JLID": JieLi ID,
    @"UID": ,
    @"PID":  ,
    @"EDR": ,
    @"SCENE": ,
    @"ISCHARGING_L": ,
    @"ISCHARGING_R": ,
    @"ISCHARGING_C": ,
    @"POWER_L": ,
    @"POWER_R": ,
    @"POWER_C": ,
    @"CHIP_TYPE": ,
    @"PROTOCOL_TYPE": ,
    @"SEQ":};
 */
extern NSString *kJL_MANAGER_HEADSET_ADV;

#pragma mark ---> Set command success/error reply (earbuds)
/**
    0x00: Success
    0x01: Setting failed because of game mode
    0x02: Bluetooth name length exceeds the limit
    0x03: Failed to set the flashing light in non-Bluetooth mode
 */
extern NSString *kJL_MANAGER_HEADSET_SET_ERR;

#pragma mark ---> Turn device advertising off or on (earbuds)
/**
 @param enable Enable bit
 */
-(void)cmdHeadsetAdvEnable:(BOOL)enable;

#pragma mark ---> Actions the host must take after ADV settings are synced.
/**
  1: Update configuration information, restart required to take effect.
  2: Sync timestamp
  3: Request the phone to reconnect BLE
  4: Sync device information
 */
extern NSString *kJL_MANAGER_HEADSET_TIPS;

#pragma mark ---> Transmit frequency
/**
@param fmtx  Frequency
*/
-(void)cmdSetFMTX:(uint16_t)fmtx;

#pragma mark ---> Set the earbud ANC mode list
/**
 *  Set the earbud ANC mode list
 *  @param array  Frequency, array of JL_AncMode NSNumber objects @[@(JL_AncMode_Normal), @(JL_AncMode_NoiseReduction)]
 */
-(void)cmdHeadsetAncArray:(NSArray*)array;

#pragma mark ---> Earbud active noise cancelling ANC settings
-(void)cmdSetANC:(JLModel_ANC*)model;



// MARK: - Dual-device connection commands

typedef void(^JL_MulitLinksInfo_BK)(JL_CMDStatus status,NSArray <JLTWSAddrNameInfo *>* __nullable phoneInfos);

/// Device uploads the dual-device connection information list
extern NSString* kJL_MULIT_NAME_LIST;

/// Get the names of phones connected to the device
/// Notify the device to upload the dual-device connection information list
/// @param result List of names of phones connected to the device
-(void)cmdGetDeviceInfoListResult:(JL_MulitLinksInfo_BK)result;

/// Notify the device of the connected phone's address and binding information
/// - Parameters:
///   - addr: Phone EDR address
///   - name: Phone Bluetooth name
///   - result: result
-(void)cmdBindDeviceInfo:(NSData *)addr phone:(NSString *)name result:(JL_MulitLinksInfo_BK)result;

/// Dual-device connection switch
/// @param dragWithMore Switch state
/// @param addr Phone's classic Bluetooth address (obtained via cmdGetDeviceInfoList)
/// @param result   Result callback
-(void)setDragWithMore:(BOOL)dragWithMore phoneBleAddr:(NSData *) addr result:(JL_CMD_RESPOND)result;

@end

NS_ASSUME_NONNULL_END
