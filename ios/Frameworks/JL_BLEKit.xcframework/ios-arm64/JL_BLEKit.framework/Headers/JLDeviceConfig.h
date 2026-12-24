//
//  JLDeviceConfig.h
//  JL_BLEKit
//
//  Created by EzioChan on 2022/10/31.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

@class ECOneToMorePtl;
@class JLDeviceConfigTws;
@class JLDeviceConfigModel;

NS_ASSUME_NONNULL_BEGIN
typedef void(^JLConfigRsp)(JL_CMDStatus status, uint8_t sn, JLDeviceConfigModel* __nullable config);

typedef void(^JLConfigTwsRsp)(JL_CMDStatus status, uint8_t sn, JLDeviceConfigTws* __nullable config);


/// Firmware settings configuration callback protocol
/// When conforming, you can add the conformance through the parent class's - (void)addDelegate:(id)delegate method
@protocol JLConfigPtl <NSObject>

@optional
/// Listen callback protocol
/// - Parameter configModel: firmware settings configuration callback
-(void)deviceConfigWith:(JLDeviceConfigModel *)configModel;

/// TWS listen callback protocol
/// - Parameter configModel: firmware settings configuration callback
-(void)deviceTwsConfigWith:(JLDeviceConfigTws *)configModel;

@end

@interface JLDeviceConfig : ECOneToMorePtl

+(instancetype)share;

/// Watch queries the device's current firmware configuration content
/// - Parameters:
///   - manager: manager
///   - result: callback of the function configuration content
-(void)deviceGetConfig:(JL_ManagerM *)manager result:(JLConfigRsp)result;

/// When managing multiple watches, the related device configuration can be obtained by the corresponding device UUID
/// - Parameter entity: device uuidStr
-(JLDeviceConfigModel *_Nullable)deviceGetConfigWithUUID:(NSString *)uuidStr;

/// TWS queries the device's current firmware configuration content
/// - Parameters:
///   - manager: manager
///   - result: callback of the function configuration content
-(void)deviceTwsGetConfig:(JL_ManagerM *)manager result:(JLConfigTwsRsp)result;

/// When managing multiple Tws devices, the related device configuration can be obtained by the corresponding device UUID
/// - Parameter entity: device uuidStr
-(JLDeviceConfigTws *)deviceGetTwsConfigWithUUID:(NSString *)uuidStr;


/// Private test interface, do not use
/// - Parameter data: used for test data
/// - Parameter st: whether to turn on test mode
-(void)pDeviceTest:(NSData *)data Status:(BOOL)st;

@end

NS_ASSUME_NONNULL_END
