//
//  JL_CustomManager.h
//  JL_BLEKit
//  Created by Li Fang on 2021/12/21.
//  Modify by EzioChan on 2023/03/16.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JL_FunctionBaseManager.h"
#import "JL_TypeEnum.h"
#import "JL_Tools.h"

NS_ASSUME_NONNULL_BEGIN

/// Custom data returned by the device
extern NSString *kJL_MANAGER_CUSTOM_DATA;
/// Custom data returned by the device (reply packet)
extern NSString *kJL_MANAGER_CUSTOM_DATA_RSP;


@protocol JLCustomCmdPtl <NSObject>

/// Custom data content replied by the device
/// - Parameters:
///   - device: device handle
///   - data: reply data content
-(void)customCmdResponse:(JL_ManagerM *)manager Status:(uint8_t)status WithData:(NSData *)data;

/// Request initiated by the device
/// - Parameters:
///   - device: device
///   - data: request data content
///   - isNeedResponse: whether a reply is needed
///   - sn: sequence number
-(void)customCmdRequire:(JL_ManagerM *)manager WithData:(NSData *)data isNeedResponse:(BOOL)isNeedResponse SN:(uint8_t)sn;


@end

/// User custom data
@interface JL_CustomManager : JL_FunctionBaseManager

/// Data callback delegate
@property(nonatomic,weak)id<JLCustomCmdPtl> delegate;

#pragma mark ---> User custom data

/// User custom data
/// @param data data content
/// @param result reply
-(void)cmdCustomData:(NSData* __nullable)data
              Result:(JL_CMD_RESPOND __nullable)result __attribute__((deprecated("use cmdCustomData:isNeedResponse:Result:")));

/// User custom data
/// @param data data content
/// @param isNeedResponse whether a reply is needed
/// @param result reply
-(void)cmdCustomData:(NSData *)data isNeedResponse:(BOOL)isNeedResponse Result:(JL_CMD_RESPOND __nullable)result;

/// Reply to user custom data
/// @param sn sequence number (the one sent by the device)
/// @param data data
-(void)cmdCustomResponse:(uint8_t)sn
                    Data:(NSData* __nullable)data;

@end

NS_ASSUME_NONNULL_END
