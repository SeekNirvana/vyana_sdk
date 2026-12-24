//
//  JLAiManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/8/9.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN

//MARK: - JLOpenPlatformInfo
/// Platform interface authentication information
@interface JLOpenPlatformInfo : NSObject
/// Version number
@property(nonatomic,assign)uint8_t version;
/// Platform ID
@property(nonatomic,copy)NSString *appID;
/// app key
@property(nonatomic,copy)NSString *appKey;
/// Secret key of the app
@property(nonatomic,copy)NSString *appSecret;
/// Raw data
@property(nonatomic,copy)NSData *basicData;

-(instancetype)initData:(NSData *)data;

@end

/// Platform interface authentication information
@interface JLOpenPlatformMessage : NSObject
/// Version number
@property(nonatomic,assign)uint8_t version;
/// Supported platform information
@property(nonatomic,copy)NSArray <JLOpenPlatformInfo *>* infoArray;

-(instancetype)initData:(NSData *)dt;

@end

/// Screen size
@interface JLDialSize : NSObject

/// width
@property(nonatomic,assign) uint16_t width;

/// height
@property(nonatomic,assign) uint16_t height;

/// Initialize
/// - Parameters:
///   - width: width
///   - height: height
+(JLDialSize *)makeSize:(uint16_t)width Height:(uint16_t)height;

@end

//MARK: - JLAiManager
@class JL_ManagerM;
@class JLAiManager;

@protocol JLAIManagerDelegate <NSObject>

/// Device callback/pushed result
/// - Parameter mgr: JLAiManager
-(void)jlaiUpdateStatus:(JLAiManager *)mgr;

@optional
///  JLOpenPlatformInfo information actively pushed by the device
/// - Parameters:
///   - mgr: device
///   - infoArray: [JLOpenPlatformInfo]
-(void)jlaiUpdateDevAiOpenPlatforms:(JLAiManager *)mgr Info:(JLOpenPlatformMessage *)info;


@end

typedef void(^JLOpenPFBlock)(JLOpenPlatformMessage *message,JL_CMDStatus result);

/// AI state management class
/// This interface applies to some devices that support device intercom; before use, initialize this class and adopt the delegate: JLAIManagerDelegate
/// After initialization you must actively get the status to obtain the first status content
///
@interface JLAiManager : NSObject

/// Version number
@property(assign,nonatomic)uint8_t version;

/// 0x00: default state
/// 0x01: enter the AI screen
/// 0x02: exit the AI screen
@property(assign,nonatomic)uint8_t status;

/// Callback delegate
@property(weak,nonatomic)id<JLAIManagerDelegate> delegate;

/// Get the AI status
///- Parameters:
///   - manager: device object
-(void)getStatus:(JL_ManagerM *)manager;

/// Set the status of the device
/// - Parameters:
///   - manager: device object
///   - result: callback result
-(void)setToDevice:(JL_ManagerM *)manager result:(JL_CMD_RESPOND _Nullable)result;


/// Get the platform interface authentication information; this requires first getting JLDeviceConfig
/// Based on the exportFunc property of JLDeviceConfigModel, its
/// spOpenInfo determines whether getting platform open interface information is supported
/// - Parameters:
///   - manager: device object
///   - result: callback result
-(void)getOpenPlatformInfo:(JL_ManagerM *)manager result:(JLOpenPFBlock _Nullable)result;

@end

NS_ASSUME_NONNULL_END
