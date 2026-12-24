//
//  JLAdvParse.h
//  JL_AdvParse
//
//  Created by EzioChan on 2023/1/31.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


typedef NS_ENUM(UInt8,JL_AdvType) {
    JL_AdvTypeSoundBox              = 0,     // Speaker type
    JL_AdvTypeChargingBin           = 1,     // Charging case type
    JL_AdvTypeTWS                   = 2,     // TWS earphone type
    JL_AdvTypeHeadset               = 3,     // Ordinary earphone type
    JL_AdvTypeSoundCard             = 4,     // Sound card type
    JL_AdvTypeWatch                 = 5,     // Watch type
    JL_AdvTypeTradition             = 6,     // Legacy device type
};


typedef NS_ENUM(NSInteger,JL_DeviceType) {
    JL_DeviceTypeSoundBox           = 0,     // AI speaker type
    JL_DeviceTypeChargingBin        = 1,     // Charging case type
    JL_DeviceTypeTWS                = 2,     // TWS earphone type
    JL_DeviceTypeHeadset            = 3,     // Ordinary earphone type
    JL_DeviceTypeSoundCard          = 4,     // Sound card type
    JL_DeviceTypeWatch              = 5,     // Watch type
    JL_DeviceTypeTradition          = -1,    // Legacy device type
};


/// Advertising packet parser
@interface JLAdvParse : NSObject

/// Print the version of the current SDK
+(void)sdkVersion;

/// Parse the content of a device advertising packet
/// @param key Filter code (only effective for legacy devices; leave empty by default)
/// @param advertData Bluetooth advertising dictionary
+(NSDictionary*)bluetoothAdvParse:(NSData *_Nullable)key AdvData:(NSDictionary*_Nonnull)advertData;

#pragma mark - Reconnect advertising packet information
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
