//
//  JL_CallManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/12/16.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>
NS_ASSUME_NONNULL_BEGIN

@interface JL_CallManager : JL_FunctionBaseManager

#pragma mark ---> Make a phone call
/**
 @param number phone number
 @param result reply
 */
-(void)cmdPhoneCall:(NSString*)number Result:(JL_CMD_RESPOND __nullable)result;

#pragma mark ---> Device call state
extern NSString *kJL_MANAGER_CALL_STATUS;

#pragma mark - Project API
#pragma mark ---> Notify the device how to play the incoming caller number
/**
 Notify the device how to play the incoming caller number
 @param way        normal mode: 0x00  play file mode: 0x01
 */
-(void)cmdPhoneNumberOnWay:(uint8_t)way;

@end

NS_ASSUME_NONNULL_END
