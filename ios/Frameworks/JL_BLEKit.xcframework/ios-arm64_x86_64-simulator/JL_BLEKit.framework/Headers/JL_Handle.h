//
//  JL_Handle.h
//  JL_BLEKit
//
//  Created by zhihui liang on 2018/11/10.
//  Copyright © 2018 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FlashOperateManager.h>
#import <JL_BLEKit/JL_BLEAction.h>
#import <JL_BLEKit/JL_RCSP.h>

NS_ASSUME_NONNULL_BEGIN

/**
 *  Callback for receiving an XM_PKG returned by the device.
 */
extern NSString *kJL_CMD_RECEIVE;       // XM_RCSP [receive]

@protocol JL_HandleDelegate <NSObject>
@optional
-(void)onHandleOutputPKG:(JL_PKG*)pkg;
@end

@interface JL_Handle : NSObject
@property(nonatomic,weak)id<JL_HandleDelegate>delegate;

/**
Input BLE data
@param data  data from the device
*/
-(void)inputHandleData:(NSData*)data;

/** [Example]
Send a JL_PKG data packet to the device.
@param pkg JL_PKG data model
@param name device name
*/
-(NSData*)sendPackage:(JL_PKG*)pkg WithName:(NSString*)name;

+(void)logPackage:(JL_PKG*)pkg WithName:(NSString *__nullable)name IsSend:(BOOL)isSend;

@end

NS_ASSUME_NONNULL_END
