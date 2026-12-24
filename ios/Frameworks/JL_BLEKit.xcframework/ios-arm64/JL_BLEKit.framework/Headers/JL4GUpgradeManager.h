//
//  JL4GUpgradeManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/12/18.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLPublicSettingBlocks.h"

NS_ASSUME_NONNULL_BEGIN
/// 4G upgrade status enumeration
typedef NS_ENUM(uint8_t, JL4GUpgradeStatus) {
    /// Complete
    JL4GUpgradeStatusFinish = 0x00,
    /// Start
    JL4GUpgradeStatusStart = 0x01,
    /// Transferring
    JL4GUpgradeStatusTransporting = 0x02,
    /// Device processing
    JL4GUpgradeStatusDeviceProcessing = 0xff
};

@class JL4GUpgradeManager;

/// 4G upgrade delegate callback
@protocol JL4GUpgradeDelegate  <NSObject>

/// Upgrade result
/// - Parameters:
///   - mgr: 4G upgrade management object
///   - status: upgrade status
///   - progress: upgrade progress
///   - code: result code
///     0x00 upgrade succeeded
///     0x01 upgrade failed
///     0x02 upgrade timed out
///   - error: error information
-(void)jl4GUpgradeResult:(JL4GUpgradeManager *)mgr Status:(JL4GUpgradeStatus) status Progress:(float)progress Code:(uint8_t)code error:(NSError * _Nullable)error;

/// Device 4G information update
/// - Parameter g4Model: 4G information
-(void)jl4GGetDeviceInfo:(JLPublic4GModel *)g4Model;

@end

@class JL_ManagerM;

/// 4G module upgrade management object
@interface JL4GUpgradeManager : NSObject

/// Singleton
+(instancetype)share;

/// 4G upgrade information
/// ⚠️The value is obtained only after first getting the module information
@property(nonatomic,strong)JLPublic4GModel *g4Model;

/// 4G upgrade delegate callback
@property(nonatomic,weak) id<JL4GUpgradeDelegate> delegate;

/// Get the 4G module information
/// - Parameters:
///   - manager: device
///   - result: callback result
-(void)cmdGetDevice4GInfo:(JL_ManagerM *)manager result:(JLPSSource4GCbk)result;


/// Start the 4G upgrade
/// - Parameters:
///   - manager: device
///   - data: upgrade data
-(void)cmdStartUpgrade4G:(JL_ManagerM *)manager Data:(NSData *)data;

/// Cancel the 4G upgrade
/// - Parameter manager: device
-(void)cmdCancel4GUpgrade:(JL_ManagerM *)manager;

@end

NS_ASSUME_NONNULL_END
