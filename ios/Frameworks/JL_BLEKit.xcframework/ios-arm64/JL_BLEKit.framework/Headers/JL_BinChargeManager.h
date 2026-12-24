//
//  JL_BinCharge.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/12/16.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_ScanSetting) {
    JL_ScanTimeout     = 0x00, // Ended by timeout
    JL_ScanInterrupt   = 0x01, // Ended by interruption
    JL_ScanFail        = 0x02, // Failed to start scanning
    JL_Scaning         = 0x03, // Scanning
};

typedef NS_ENUM(UInt8, JL_ReverberationFunType) {
    JL_ReverberationAndDynamicType       = 0x00, // Supports reverb and dynamic limiter
    JL_OnlyReverberationType             = 0x01, // Supports reverb only
    JL_OnlyDynamicLimiterType            = 0x02, // Supports dynamic limiter only
};

typedef void(^JL_CMD_VALUE_BK)(uint32_t value);
typedef void(^JL_LOW_DELAY_BK)(uint16_t mtu, uint32_t delay);

@interface JL_BinChargeManager : JL_FunctionBaseManager

#pragma mark ---> Notify the firmware of app information
// @param flag  unknown
-(void)cmdSetAppInfo:(uint8_t)flag;

#pragma mark ---> Set communication MTU
// @param mtu MTU size requested by the app
// @param result MTU size actually set
-(void)cmdSetMTU:(uint16_t)mtu Result:(JL_CMD_VALUE_BK __nullable)result;

#pragma mark ---> Start Bluetooth scanning
// @param timeout timeout duration
// @param result  0: success 1: failure
-(void)cmdBTScanStartTimeout:(uint16_t)timeout Result:(JL_CMD_VALUE_BK __nullable)result;

#pragma mark ---> Push Bluetooth scan results
// Returns an array of [Bluetooth data structures]
// @see JLBTModel
extern NSString *kJL_MANAGER_BT_LIST_RESULT;

#pragma mark ---> Stop Bluetooth scanning (APP-->firmware)
// @param reason  0: ended by timeout  1: ended by interruption  2: failed to start scanning  3: scanning
// @param result  0: success  1: failure
-(void)cmdBTScanStopReason:(JL_ScanSetting)reason Result:(JL_CMD_VALUE_BK __nullable)result;

#pragma mark ---> Stop Bluetooth scanning (firmware-->APP)
// 0: ended by timeout  1: ended by interruption  2: failed to start scanning  3: scanning
extern NSString *kJL_MANAGER_BT_SCAN_STOP_NOTE;

#pragma mark ---> Notify the firmware to connect to the specified Bluetooth device
// @param addr Bluetooth device address [setting 0x00 00 00 00 00 00 disconnects the peripheral]
// @param result  0: success  1: failure
-(void)cmdBTConnectAddress:(NSData*)addr Result:(JL_CMD_VALUE_BK __nullable)result;

extern NSString *kJL_MANAGER_ID3_Title;
extern NSString *kJL_MANAGER_ID3_Artist;
extern NSString *kJL_MANAGER_ID3_Album;
extern NSString *kJL_MANAGER_ID3_Time;
extern NSString *kJL_MANAGER_ID3_Current;
extern NSString *kJL_MANAGER_ID3_PlayPush;

#pragma mark ---> Actively set ID3 playback state
-(void)setID3_Status:(uint8_t)st;

#pragma mark ---> ID3 play/pause
-(void)cmdID3_PP;

#pragma mark ---> ID3 previous track
-(void)cmdID3_Before;

#pragma mark ---> ID3 next track
-(void)cmdID3_Next;

#pragma mark ---> ID3 start/pause music information push
-(void)cmdID3_PushEnable:(BOOL)enable;

#pragma mark ---> Set treble and bass [-12,+12]
-(void)cmdSetLowPitch:(int)p_low HighPitch:(int)p_high;

#pragma mark ---> Set reverb values [depth and intensity][0,100] and limiter value [-60,0]
/// Set reverb values
/// @param depthValue depth 0-100
/// @param intensityValue intensity 0-100
/// @param dynamicLimiterValue dynamic limiter value -60 - 0
/// @param reverOn whether it is on
/// @param type reverb type
-(void)cmdSetReverberation:(int)depthValue
            IntensityValue:(int)intensityValue
       DynamicLimiterValue:(int)dynamicLimiterValue
          SwtichReverState:(int)reverOn
                   FunType:(JL_ReverberationFunType)type;

#pragma mark ---> Get low latency parameters
-(void)cmdGetLowDelay:(JL_LOW_DELAY_BK __nullable)result;


@end

NS_ASSUME_NONNULL_END
