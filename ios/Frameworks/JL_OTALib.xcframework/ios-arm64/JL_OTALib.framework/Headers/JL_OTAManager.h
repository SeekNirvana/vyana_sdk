//
//  JL_OTAManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/11/16.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JLLogHelper/JLLogHelper.h>

NS_ASSUME_NONNULL_BEGIN
@class JLOtaReConnectOption;

typedef NS_ENUM(UInt16, JL_OTAResult) {
    /// OTA upgrade succeeded
    JL_OTAResultSuccess = 0x00,
    /// OTA upgrade failed
    JL_OTAResultFail = 0x01,
    /// OTA upgrade data is empty
    JL_OTAResultDataIsNull = 0x02,
    /// OTA command failed
    JL_OTAResultCommandFail = 0x03,
    /// Failed to find the OTA identifier offset
    JL_OTAResultSeekFail = 0x04,
    /// OTA upgrade firmware information error
    JL_OTAResultInfoFail = 0x05,
    /// Device voltage is low for OTA upgrade
    JL_OTAResultLowPower = 0x06,
    /// Failed to enter OTA upgrade mode
    JL_OTAResultEnterFail = 0x07,
    /// OTA upgrade in progress
    JL_OTAResultUpgrading = 0x08,
    /// OTA requires reconnecting the device (uuid method)
    JL_OTAResultReconnect = 0x09,
    /// OTA requires a device restart
    JL_OTAResultReboot = 0x0a,
    /// OTA preparing
    JL_OTAResultPreparing = 0x0b,
    /// OTA preparation complete
    JL_OTAResultPrepared = 0x0f,
    /// The device is already upgrading
    JL_OTAResultStatusIsUpdating = 0x10,
    /// Multiple devices are connected with the current firmware, please disconnect the other device manually
    JL_OTAResultFailedConnectMore = 0x11,
    /// Upgrade data check failed, SN repeated multiple times
    JL_OTAResultFailSameSN = 0xe0,
    /// Upgrade cancelled
    JL_OTAResultCancel = 0xe1,
    /// Upgrade data check failed
    JL_OTAResultFailVerification = 0xf1,
    /// Upgrade failed
    JL_OTAResultFailCompletely = 0xf2,
    /// Upgrade data check failed, wrong encryption Key
    JL_OTAResultFailKey = 0xf3,
    /// Upgrade file error
    JL_OTAResultFailErrorFile = 0xf4,
    /// uboot mismatch
    JL_OTAResultFailUboot = 0xf5,
    /// Length error during upgrade
    JL_OTAResultFailLenght = 0xf6,
    /// Flash read/write failed during upgrade
    JL_OTAResultFailFlash = 0xf7,
    /// Command timeout during upgrade
    JL_OTAResultFailCmdTimeout = 0xf8,
    /// Same version
    JL_OTAResultFailSameVersion = 0xf9,
    /// TWS earbuds not connected
    JL_OTAResultFailTWSDisconnect = 0xfa,
    /// Earbuds not in the charging case
    JL_OTAResultFailNotInBin = 0xfb,
    /// OTA requires reconnecting the device (mac method)
    JL_OTAResultReconnectWithMacAddr = 0xfc,
    /// OTA device disconnected
    JL_OTAResultDisconnect = 0xfd,
    /// OTA requires reconnecting the device (update resources)
    JL_OTAResultReconnectUpdateSource = 0xfe,
    /// OTA unknown error
    JL_OTAResultUnknown
};

typedef NS_ENUM(UInt8, JL_OTAReconnectType) {
    JL_OTAReconnectTypeUUID = 0x00,    // OTA upgrade reconnects using uuid
    JL_OTAReconnectTypeMACAddr = 0x01, // OTA upgrade reconnects using mac address
};

typedef NS_ENUM(UInt8, JL_OtaStatus) {
    JL_OtaStatusNormal = 0, // Normal upgrade
    JL_OtaStatusForce = 1,  // Forced upgrade
};
typedef NS_ENUM(UInt8, JL_OtaHeadset) {
    JL_OtaHeadsetNO = 0,  // Earbud single backup, normal upgrade
    JL_OtaHeadsetYES = 1, // Earbud single backup, forced upgrade
};

typedef NS_ENUM(UInt8, JL_OtaWatch) {
    JL_OtaWatchNO = 0,  // Watch resources, normal upgrade
    JL_OtaWatchYES = 1, // Watch resources, forced upgrade
}__attribute__((deprecated("This enum is deprecated. Use JLOtaSourcesExtendMode instead.")));

/// OTA resource upgrade mode
typedef NS_ENUM(UInt8, JLOtaSourcesExtendMode) {
    /// Not enabled
    JLSourcesExtendModeDisable = 0,
    /// Enable normal resource upgrade mode
    JLSourcesExtendModeNormal = 1,
    /// Enable resource-only upgrade mode
    JLSourcesExtendModeSourceOnly = 2,
    /// Enable firmware-program-only upgrade mode
    JLSourcesExtendModeFirmwareOnly = 3,
};

typedef NS_ENUM(UInt8, JL_BootLoader) {
    JL_BootLoaderNO = 0,  // No need to download the Bootloader
    JL_BootLoaderYES = 1, // Need to download the BootLoader
};
typedef NS_ENUM(UInt8, JL_Partition) {
    JL_PartitionSingle = 0, // Firmware single backup
    JL_PartitionDouble = 1, // Firmware dual backup
};

typedef void (^JL_OTA_RT)(JL_OTAResult result, float progress);

typedef void (^JL_OTA_RESULT)(uint8_t status, uint8_t sn, NSData *__nullable data);

@class JL_OTAManager;

/// OTA upgrade management object callbacks
@protocol JL_OTAManagerDelegate <NSObject>

/// Data about to be sent
/// @param data data content
- (void)otaDataSend:(NSData *_Nonnull)data;

@optional
/// Callback for device status information
/// @param manager Object state
- (void)otaFeatureResult:(JL_OTAManager *_Nonnull)manager;

/// Callback for upgrade status, progress, etc.
/// @param result Status and progress information
/// @param progress Progress information
- (void)otaUpgradeResult:(JL_OTAResult)result Progress:(float)progress;

/// Cancel the OTA upgrade
- (void)otaCancel;

@end

/// OTA upgrade management object
@interface JL_OTAManager : NSObject

/// Device UUID (must be filled in by the developer)
@property(strong, nonatomic) NSString *mBLE_UUID;

/// Device name (must be filled in by the developer)
@property(strong, nonatomic) NSString *mBLE_NAME;

/// Whether only BLE is supported
@property(assign, nonatomic) BOOL bleOnly;

/// ble Bluetooth address
@property(strong, nonatomic) NSString *bleAddr;

/// SN value
@property(assign, nonatomic) uint8_t mCmdSN;

/// Device version number
@property(assign, nonatomic) uint16_t version;

/// Device version information
@property(strong, nonatomic) NSString *versionFirmware;

/// Device OTA status
@property(assign, nonatomic) JL_OtaStatus otaStatus;

/// Earphone single backup: whether a forced upgrade is needed
@property(assign, nonatomic) JL_OtaHeadset otaHeadset;

/// Watch resources: whether a forced upgrade is needed
@property(assign, nonatomic) JL_OtaWatch otaWatch __attribute__((deprecated("This property is deprecated. Use otaSourceMode instead.")));

/// Whether OTA using multiplexed space is supported
@property(assign, nonatomic) BOOL isSupportReuseSpaceOTA;

/// Resource upgrade mode type
@property(assign, nonatomic) JLOtaSourcesExtendMode otaSourceMode;

/// Single/dual backup support for device OTA
@property(assign, nonatomic) JL_Partition otaPartition;

/// Whether the device needs to download the Loader
@property(assign, nonatomic) JL_BootLoader bootloaderType;

/// OTA upgrade reconnect method
@property(assign, nonatomic) JL_OTAReconnectType otaReconnectType;

/// OTA upgrade content size (notified by the device)
@property(assign, nonatomic, readonly) int64_t otaLength;

/// Size of data already transferred
@property(assign, nonatomic, readonly) uint32_t otaSent;

/// Delegate for device interaction callbacks
@property(weak, nonatomic) id<JL_OTAManagerDelegate> delegate;

/// Get the OTA upgrade object
+ (JL_OTAManager *)getOTAManager;

/// Self-initialization is not recommended
/// Recommended to obtain it with getOTAManager
- (instancetype)init __attribute__((deprecated("Please use getOTAManager instead.")));

/// Print the data content sent by OTA
/// - Parameter status: Switch
- (void)logSendData:(BOOL)status;

/// Inform the SDK when BLE is connected
- (void)noteEntityConnected;

/// Inform the SDK when BLE is disconnected
- (void)noteEntityDisconnected;

/// Set the maximum number of packet losses
/// - Parameter count: Count
/// default: 2
- (void)maxLostCount:(int)count;

/// Set the timeout
/// - Parameter timeOut: Time
/// default: 5
- (void)cmdTimeOut:(int)timeOut;

/// Set whether reconnection is needed
/// External interference with the state machine is generally not allowed; this method is not for external use
/// - Parameter isReLink: Reconnect
- (void)setOTARelink:(BOOL)isReLink __attribute__((deprecated("Can't be used externally.")));

/// Receive data from rcsp
/// Data coming from the device
/// - Parameter data: data
- (void)cmdOtaDataReceive:(NSData *)data;

/// Query the device OTA information
/// Must be executed in all cases, and as the first step after connecting (authentication complete)
- (void)cmdTargetFeature;

/// Query the device system status
/// Must be executed when the device needs to mount external flash to upgrade properly; not needed otherwise
- (void)cmdSystemFunction;

/// OTA single backup, whether reconnecting
- (BOOL)cmdOtaIsRelinking;

#pragma mark---> OTA upgrade
/**
 Start the OTA upgrade
 @param data Upgrade data
 @param result Upgrade result
 */
- (void)cmdOTAData:(NSData *)data
            Result:(JL_OTA_RT __nullable)result;

/// OTA upgrade II
/// Specific to single backup upgrade!!!!
/// This interface can be used to start the upgrade again after OTA reconnection succeeds
/// @param result Upgrade result callback
- (void)cmdOtaDataIIResult:(JL_OTA_RT __nullable)result;

/// OTA upgrade III
/// Specific to single backup upgrade!!!
/// This interface removes the need for the external reconnect strategy of the standard OTA; reconnection is implemented internally
/// ⚠️When using this method, do not use the delegate callback information; use the Result callback information
/// @param data OTA data
/// @param option Reconnect options
/// @param result reply
-(void)cmdUpgrade:(NSData *)data Option:(JLOtaReConnectOption *_Nullable)option Result:(JL_OTA_RT _Nonnull)result;

/**
 Cancel the OTA upgrade
 @param result reply
 */
- (void)cmdOTACancelResult:(JL_OTA_RESULT __nullable)result;

/// Restart the device
- (void)cmdRebootDevice;

/// Force restart the device
- (void)cmdRebootForceDevice;

/// Reset the OTA manager
- (void)resetOTAManager;

/// Print the OTA SDK version
+ (NSString *)logSDKVersion;

@end

NS_ASSUME_NONNULL_END
