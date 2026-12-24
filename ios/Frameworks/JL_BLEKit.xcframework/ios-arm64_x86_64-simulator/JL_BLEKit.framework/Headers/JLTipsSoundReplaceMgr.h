//
//  JLTipsSoundReplay.h
//  JL_BLEKit
//
//  Created by EzioChan on 2025/5/14.
//  Copyright © 2025 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_BLEKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^JLTipsVoiceBlock)(JL_CMDStatus,NSData *_Nullable info);

/// Prompt tone replacement
@interface JLTipsSoundReplaceMgr : NSObject

/// Singleton
+(instancetype)share;

/// Whether replacement is in progress
-(BOOL)isReplacing;

/// Whether the prompt tone replacement query is supported
/// - Parameters:
///   - manager: device
///   - result: callback result
-(void)isSupportTipsVoiceReplace:(JL_ManagerM *)manager result:(JLConfigTwsRsp)result;

/// Get information about the prompt tones on the device
/// - Parameters:
///   - manager: device
///   - result: callback
-(void)voicesReplaceGetVoiceInfo:(JL_ManagerM *)manager Result:(JLTipsVoiceBlock)result;

/// Push prompt tone data to the device
/// - Parameters:
///   - mgr: device
///   - devhandle: device handle, the current handle must be obtained from the device storage information, see the cardInfo property of the JLModel_Device class; when the device has no requirement, set this value to 0xffffffff
///   - path: local storage path of the prompt tone
///   - isReborn: whether to restart the device when done
///   - result: callback result
-(void)voicesReplacePushDataRequest:(JL_ManagerM *)mgr DevHandle:(NSData *)devhandle TonePath:(NSString *)path IsReborn:(BOOL)isReborn Result:(JL_BIGFILE_RT __nullable)result;

@end

NS_ASSUME_NONNULL_END
