//
//  DFNotice.h
//  IPCamera
//
//  Created by DFung on 16/5/27.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <UserNotifications/UserNotifications.h>



@interface DFNotice : NSObject

/**
 *  Post a notification
 *
 *  @param name  :Notification name
 *  @param object:Object passed along
 */
+(void)post:(NSString*)name Object:(id)object;

/**
 *  Observe a notification
 *
 *  @param name  :Notification name
 *  @param action:Method to invoke
 *  @param own   :Observer
 */
+(void)add:(NSString*)name Action:(SEL)action Own:(id)own;

/**
 *  Stop observing
 *
 *  @param name:Notification name
 *  @param own :Observer
 */
+(void)remove:(NSString*)name Own:(id)own;

/** (Effective on iOS 10.0 and later.)
 *  Timed notification
 *
 *  @param date:yyyyMMddHHmmss
 *  @param repeat:0 -->do not repeat
 */
+(void)pushLocalNoticeDate:(NSString*)date
                        ID:(NSString*)noteId
                     Txt_0:(NSString*)txt_0
                     Txt_1:(NSString*)txt_1
                     Txt_2:(NSString*)txt_2
                     Badge:(NSNumber*)badge
                    Repeat:(BOOL)repeat;

@end
