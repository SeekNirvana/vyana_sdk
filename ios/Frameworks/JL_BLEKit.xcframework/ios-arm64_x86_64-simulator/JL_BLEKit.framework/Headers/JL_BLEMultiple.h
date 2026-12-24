//
//  JL_BLEMultiple.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2020/9/1.
//  Copyright © 2020 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreBluetooth/CoreBluetooth.h>
#import <UIKit/UIKit.h>

#import <JL_BLEKit/JL_EntityM.h>

NS_ASSUME_NONNULL_BEGIN

/**
 *  BLE status notification
 */
extern NSString *kJL_BLE_M_FOUND;               // Devices discovered
extern NSString *kJL_BLE_M_FOUND_SINGLE;        // Single device discovered
extern NSString *kJL_BLE_M_ENTITY_CONNECTED;    // Connection updated
extern NSString *kJL_BLE_M_ENTITY_DISCONNECTED; // Disconnected
extern NSString *kJL_BLE_M_ON;                  // BLE on
extern NSString *kJL_BLE_M_OFF;                 // BLE off
extern NSString *kJL_BLE_M_EDR_CHANGE;          // Classic Bluetooth output channel changed
extern NSString *kJL_BLE_M_SAVE_BLEADDR;        // Store the EDR address
extern NSString *kJL_BLE_M_ANCS_UPDATE;         // Device ANCS permission changed


@interface JL_BLEMultiple : NSObject
@property (strong, nonatomic) NSData   *__nullable filterKey;         // Filter code
@property (strong, nonatomic) NSData   *__nullable pairKey;           // Pairing code
@property (assign, nonatomic) BOOL                 BLE_IS_CONNECTING; // Whether a device is connecting
@property (assign, nonatomic) BOOL                 BLE_FILTER_ENABLE; // Whether [filtering is enabled]
@property (assign, nonatomic) BOOL                 BLE_PAIR_ENABLE;   // Whether [pairing is enabled]
@property (assign, nonatomic) int                  BLE_TIMEOUT;       // Connection timeout

@property (strong, nonatomic) NSMutableArray<JL_EntityM *> *blePeripheralArr;   // Discovered devices
@property (strong, nonatomic) NSMutableArray<JL_EntityM *> *bleConnectedArr;    // Connected devices
@property (assign, nonatomic) CBManagerState                bleManagerState;    // Bluetooth status
@property (strong, nonatomic) NSArray<NSNumber *> *__nullable bleDeviceTypeArr;   // Selected device type<@(JL_DeviceType)>
@property (strong, nonatomic) NSArray<NSNumber *> *__nullable managerClassArr;    // Instantiated business logic<@(JL_CLASS)>


@property (strong, nonatomic) NSString             *JL_BLE_SERVICE;   // Service number
@property (strong, nonatomic) NSString             *JL_BLE_RCSP_W;    // Command [write] channel
@property (strong, nonatomic) NSString             *JL_BLE_RCSP_R;    // Command [read] channel

+(NSString*)versionOfSDK;

/**
 Start scanning
 */
-(void)scanStart;

/**
 Continue scanning
 */
-(void)scanContinue;

/**
 Stop scanning
 */
-(void)scanStop;


/// Bluetooth central manager
-(CBCentralManager *)getCenterManaer;

/**
 Generate an Entity from the UUID.
 */
-(JL_EntityM *_Nullable)makeEntityWithUUID:(NSString*)uuid;

/// Get a previously connected entity by UUID
/// @param uuid uuid
/// @param status whether to continue Bluetooth scanning after getting it
/// @param result result
-(void)getEntityWithSearchUUID:(NSString *)uuid SearchStatus:(BOOL)status Result:(void(^)(JL_EntityM *_Nullable entity))result;
/**
 Connect the device
 @param entity Bluetooth device class
 */
-(void)connectEntity:(JL_EntityM*)entity Result:(JL_EntityM_STATUS_BK)result;


/// Connect to the device by the Mac in its ADV advertising packet
/// The ADV data format must follow the data structure of the standard TWS series of JL devices
/// @param advMac Bluetooth address in the advertising packet
/// This generally means the EDR address; developers can also agree with the firmware side to use another address, as long as the data structure stays the same
/// @param result Callback
-(void)connectEntityWithAdvMac:(NSString *)advMac Result:(JL_EntityM_STATUS_BK) result;

/// Reconnect by the device Mac
/// @param mac Mac address
/// @param result Callback
-(void)connectEntityForMac:(NSString *)mac Result:(JL_EntityM_STATUS_BK)result;

/**
 Disconnected
 */
-(void)disconnectEntity:(JL_EntityM*)entity Result:(JL_EntityM_STATUS_BK)result;

/**
 Update the name information
*/
-(void)updateHistoryRename:(NSString*)name withUuid:(NSString*)uuid;

/// Clear the history
/// After deletion, information may be empty when reconnecting from the history
/// Generally used after a bound device has been deleted
-(void)cleanHistoryDeviceCache;

/// Get the currently connecting entity
-(JL_EntityM *__nullable)connectingEntity;

/**
 Return the classic Bluetooth information
 @return @{@"ADDRESS":@"7c9a1da7330e",
           @"TYPE"   :@"BluetoothA2DPOutput",
           @"NAME"   :@"earphone"}
 */
+(NSDictionary*)outputEdrInfo;

/**
 Returns the Classic Bluetooth EDR list
 @return Bluetooth EDR list
 */
+(NSArray<NSString *>*)outputEdrList;


#pragma mark - OTA upgrade
/**
 *  OTA upgrade function
 *  @param mBleEntityM Bluetooth device currently being OTA upgraded (JL_EntityM)
 *  @param otaFilePath path of the OTA upgrade file
 *  @param result callback for the OTA upgrade process
 */
- (void)otaFuncWithEntityM:(JL_EntityM *)mBleEntityM
              withFilePath:(NSString *)otaFilePath
                    Result:(JL_OTA_RT __nullable)result;
- (void)setOtaReconnectBleAddr:(NSString* __nullable)addr;

@end

NS_ASSUME_NONNULL_END
