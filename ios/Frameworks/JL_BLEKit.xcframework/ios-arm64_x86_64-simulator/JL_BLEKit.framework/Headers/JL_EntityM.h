//
//  JL_EntityM.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2020/9/1.
//  Copyright © 2020 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreBluetooth/CoreBluetooth.h>
#import <UIKit/UIKit.h>
#import <JL_BLEKit/JL_Tools.h>
#import <JL_BLEKit/JL_ManagerM.h>
#import <JL_AdvParse/JLAdvParse.h>

NS_ASSUME_NONNULL_BEGIN
//@class JL_EntityM;
typedef NS_ENUM(NSInteger, JL_EntityM_Status) {
    JL_EntityM_StatusBleOFF         = 0,    // BLE Bluetooth is not turned on
    JL_EntityM_StatusConnectFail    = 1,    // BLE connection failed
    JL_EntityM_StatusConnecting     = 2,    // BLE is connecting
    JL_EntityM_StatusConnectRepeat  = 3,    // BLE duplicate connection
    JL_EntityM_StatusConnectTimeout = 4,    // BLE connection timed out
    JL_EntityM_StatusConnectRefuse  = 5,    // BLE rejected
    JL_EntityM_StatusPairFail       = 6,    // Pairing failed
    JL_EntityM_StatusPairTimeout    = 7,    // Pairing timed out
    JL_EntityM_StatusPaired         = 8,    // Paired
    JL_EntityM_StatusMasterChanging = 9,    // Primary/secondary switch in progress
    JL_EntityM_StatusDisconnectOk   = 10,   // Disconnected successfully
    JL_EntityM_StatusNull           = 11,   // Entity is empty
};
typedef void(^JL_EntityM_STATUS_BK)(JL_EntityM_Status status);

@interface JL_EntityM : NSObject<NSCopying>

/// Command center
@property(nonatomic,strong) JL_ManagerM   *mCmdManager;

/// BLE peripheral
@property(nonatomic,readonly,copy) CBPeripheral  *mPeripheral;
/// Service number AE00
@property(nonatomic,strong) NSString        *mSERVICE;
/// Command [write] channel AE01
@property(nonatomic,strong) NSString        *mRCSP_W;
/// Command [read] channel AE02
@property(nonatomic,strong) NSString        *mRCSP_R;
/// Filter code
@property(nonatomic,strong) NSData *__nullable mFilterKey;
/// Pairing code
@property(nonatomic,strong) NSData *__nullable mPairKey;
/// Advertising data
@property(strong,nonatomic) NSData          *mAdvData;

/// Connection timeout
@property(nonatomic,assign) int             mBLE_TIMEOUT;
/// Whether [filtering is enabled]
@property(nonatomic,assign) BOOL            mBLE_FILTER_ENABLE;
/// Whether [pairing is enabled]
@property(nonatomic,assign) BOOL            mBLE_PAIR_ENABLE;
/// Whether pairing is complete
@property(nonatomic,assign) BOOL            mBLE_IS_PAIRED;
/// Whether OTA is needed
@property(nonatomic,assign) BOOL            mBLE_NEED_OTA;
@property(nonatomic,assign) BOOL            isFrom_HISTROY;
@property(nonatomic,assign) BOOL            isBLE_CHANGE;
@property(nonatomic,assign) BOOL            isCMD_PREPARED;

@property(strong,nonatomic) NSString        *mUUID;
@property(strong,nonatomic) NSNumber        *mRSSI;
@property(readonly,copy,nonatomic)NSString  *mItem;
/**
 * mType value description:
 *  -1: traditional device
 *  0: AI speaker
 *  1: TWS
 *  2: digital charging case
 *  3: ordinary headphones
 *  4: sound card type
 *  5: watch type
 */
@property(assign,nonatomic) JL_DeviceType   mType;
@property(assign,nonatomic) BOOL            isExclusive;
@property(assign,nonatomic) BOOL            isBound;
@property(assign,nonatomic) BOOL            isEdrLinked;
@property(assign,nonatomic) BOOL            isCharging;
@property(assign,nonatomic) BOOL            isCharging_L;
@property(assign,nonatomic) BOOL            isCharging_R;
@property(assign,nonatomic) BOOL            isCharging_C;
@property(assign,nonatomic) uint8_t         mPower;
@property(assign,nonatomic) uint8_t         mPower_L;
@property(assign,nonatomic) uint8_t         mPower_R;
@property(assign,nonatomic) uint8_t         mPower_C;
@property(strong,nonatomic) NSString        *mVID __attribute__((deprecated("Deprecated, use mUID instead")));
@property(strong,nonatomic) NSString        *mUID;
@property(strong,nonatomic) NSString        *mPID;
@property(strong,nonatomic) NSString        *mEdr;
@property(strong,nonatomic) NSString        *mBleAddr;            // Required for OTA devices
@property(assign,nonatomic) uint8_t         mChipType;            // 0: 690x 1: 692x 2: 693x
@property(assign,nonatomic) uint8_t         mProtocolType;        // Default 0x00
/**
 0x00 - dismiss: do not show the popup
 0x01 - unconnected: Classic Bluetooth not connected
    iOS: do not show battery level, ask to connect XXX manually
    Android: do not show battery level, show a connect button
 0x02 - connected: Classic Bluetooth connected
    iOS: check whether the connected Classic Bluetooth name matches; if not connected or the name differs,
         show "Device is already in use". If it matches, show battery level and other information.
    Android: check whether the connected Classic Bluetooth MAC matches; if not connected or the MAC differs,
             show "Device is already in use". If it matches, show battery level and other information.
 0x03 - connecting: device is reconnecting automatically
    Android and iOS show "Device is reconnecting automatically"
 0x04 - connectionless: device cannot be connected (the pairing button must be pressed)
    Android and iOS show how to pair
 */
@property(assign,nonatomic) int8_t          mScene;

/// Seq increases by 1 on each power-on; the app uses it to tell whether it is the same power-on
@property(assign,nonatomic) uint8_t         mSeq;

/// TWS pairing flag, 0: not paired 1: paired
@property(assign,nonatomic) uint8_t         mTWS_Paired;

/// 0: lid closed 1: lid open
@property(assign,nonatomic) uint8_t         mTWS_Cap;

/// 0: charging mode 1: transmit mode
@property(assign,nonatomic) uint8_t         mTWS_Mode;
/// Primary/secondary flag (0: secondary, 1: primary)
@property(assign,nonatomic) uint8_t         mHeadsetMaster;

/// Connection flag (0: connectable 1: not connectable)
@property(assign,nonatomic) uint8_t         mHeadsetLinkEnable;
/**
 *  mWatchScene value description:
 *  0x00: Classic Bluetooth not connected
 *  0x01: Classic Bluetooth connected
 *  0x02: device is reconnecting
 *  0x03: device cannot be connected (pairing mode must be entered manually)
 */
/// Connection flag (0: connectable 1: not connectable)
@property(assign,nonatomic) uint8_t         mWatchScene;

/// Connection method 0: ble 1: spp
@property(assign,nonatomic) uint8_t         mWatchWay;

/// Special device type
@property(assign,nonatomic) JLDevSpecialType  mSpecialType;

-(void)setBlePeripheral:(CBPeripheral *)mPeripheral;
-(void)setBleItem:(NSString *)mItem;

/**
 Update delegate
*/
-(void)updateDelegate;

/**
 Release timer
*/
-(void)releaseEntityTimer;

/**
 Send RCSP data
 @param data data
 @return whether it has been sent
 */
-(BOOL)writeRcspData:(NSData*)data;

/**
Adjust sending parameters
@param isGame whether it is game mode
@param mtu number of bytes sent per packet
@param delay delay time (milliseconds)
*/
-(void)setGameMode:(BOOL)isGame MTU:(NSUInteger)mtu Delay:(int)delay;


-(void)flashFinishedAction;


#pragma mark - Connection timeout management
-(void)startTimeout:(int)code;
-(void)stopTimeout;

#pragma mark - EntityM model conversion
-(void)updateEntity:(NSDictionary*)dic;
+(JL_EntityM*)changeToEntity:(NSDictionary*)dic;
+(NSArray*)turnToEntityArray:(NSArray*)array;

@end

NS_ASSUME_NONNULL_END
