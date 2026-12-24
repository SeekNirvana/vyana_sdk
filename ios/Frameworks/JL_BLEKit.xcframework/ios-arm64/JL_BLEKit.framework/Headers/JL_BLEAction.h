//
//  JL_BLEAction.h
//  JL_BLEKit
//
//  Created by zhihui liang on 2018/11/10.
//  Copyright © 2018 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/**
 *  BLE data notification
 */
extern NSString *kJL_RCSP_RECEIVE;      // Rcsp data [receive]
extern NSString *kJL_RCSP_SEND;         // Rcsp data [send]


typedef void(^ATC_Block)(BOOL ret);
@protocol JL_BLEActionDelegate <NSObject>
@optional
-(void)onPairOutputData:(NSData*)data;

@end

@interface JL_BLEAction : NSObject
@property(nonatomic,weak)id<JL_BLEActionDelegate>delegate;

+(id)sharedMe;

/**
 Filter out other Bluetooth devices
 @param key filter code
 @param advertData Bluetooth advertising dictionary
 @return NSDictionary dictionary of information contained in the advertising packet
 */
+(NSDictionary*)bluetoothKey_1:(NSData*)key Filter:(NSDictionary*)advertData;

/**
 Bluetooth device pairing
 @param pKey pairing code
 @param bk   pairing callback YES: success NO: failure
 */
-(void)bluetoothPairingKey:(NSData *__nullable)pKey Result:(ATC_Block)bk;
-(void)inputPairData:(NSData*)rData;

#pragma mark - Bluetooth reconnect based on the advertising packet

/**
 *  Get the Bluetooth address tagged 'JLOTA' in kCBAdvDataManufacturerData of the advertising packet
 *  @param kCBAdvDataManufacturerData Advertising packet
 */
+ (NSString * _Nullable)otaBleMacAddressFromCBAdvDataManufacturerData:(NSData *)kCBAdvDataManufacturerData;

/**
 *  Check whether the current Bluetooth address equals the Bluetooth address in kCBAdvDataManufacturerData of the advertising packet
 *  @param otaBleMacAddress Bluetooth address of the device being upgraded over ota
 *  @param kCBAdvDataManufacturerData Advertising packet
 */
+ (Boolean)otaBleMacAddress:(NSString *)otaBleMacAddress isEqualToCBAdvDataManufacturerData:(NSData *)kCBAdvDataManufacturerData;

@end

NS_ASSUME_NONNULL_END
