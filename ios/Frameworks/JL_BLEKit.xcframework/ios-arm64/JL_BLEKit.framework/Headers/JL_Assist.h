//
//  JL_Assist.h
//  QCY_Demo
//
//  Created by JieLi Technology on 2021/8/12.
//  Copyright © 2021 JieLi Technology. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>

NS_ASSUME_NONNULL_BEGIN
typedef void(^JL_Assist_BK)(BOOL isPaired);

@class JL_ManagerM;

@interface JL_Assist : NSObject
@property(strong,nonatomic)JL_ManagerM        *mCmdManager;   // Command center
@property(strong,nonatomic)NSString           *mService;      // Service number
@property(strong,nonatomic)NSString           *mRcsp_W;       // Characteristic: RCSP write
@property(strong,nonatomic)NSString           *mRcsp_R;       // Characteristic: RCSP read
@property(strong,nonatomic)NSData *__nullable mPairKey;       // Handshake (pairing) key
@property(assign,nonatomic)BOOL               mNeedPaired;    // Whether pairing is needed
@property(assign,nonatomic)BOOL               mLogData;       // Whether to print raw data
@property(assign,nonatomic)NSInteger          mLimitMtu;      // (Default 40) Reduce the data amount from the maximum MTU

/// Execute in a method '- (void)centralManagerDidUpdateState:'
/// @param state CBManagerState
-(void)assistUpdateState:(CBManagerState)state;

/// Execute in a method '- (void)centralManager:didDisconnectPeripheral:error:'
/// @param peripheral CBPeripheral
-(void)assistDisconnectPeripheral:(CBPeripheral *)peripheral;


/// Execute in a method '- (void)peripheral:didDiscoverServices:'
/// @param service CBService
/// @param peripheral CBPeripheral
-(void)assistDiscoverCharacteristicsForService:(CBService*)service
                                    Peripheral:(CBPeripheral*)peripheral;

/// Execute in a method '- (void)peripheral:didUpdateNotificationStateForCharacteristic:error:'
/// @param characteristic CBCharacteristic
/// @param peripheral CBPeripheral
/// @param result JL_Assist_BK (YES: pairing succeeded   NO: pairing failed)
-(void)assistUpdateCharacteristic:(nonnull CBCharacteristic *)characteristic
                       Peripheral:(CBPeripheral*)peripheral
                           Result:(JL_Assist_BK)result;

/// Execute in a method '- (void)peripheral:didUpdateValueForCharacteristic:error:'
/// @param characteristic CBCharacteristic
-(void)assistUpdateValueForCharacteristic:(CBCharacteristic *)characteristic;


@end

NS_ASSUME_NONNULL_END
