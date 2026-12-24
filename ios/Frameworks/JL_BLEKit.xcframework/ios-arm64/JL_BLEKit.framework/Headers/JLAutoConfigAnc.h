//
//  JLAutoConfigAnc.h
//  JL_BLEKit
//
//  Created by EzioChan on 2022/10/28.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//


#import "ECOneToMorePtl.h"

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;

typedef void(^AutoConfigResult)(BOOL status);

@protocol JLAutoConfigAncPtl <NSObject>


/// The device is re-detecting for adaptive noise reduction
-(void)autoConfigDidConfiging;
/// Failed to set adaptive noise reduction
-(void)autoConfigDidFailed;
/// Adaptive noise reduction was set successfully
-(void)autoConfigDidSucceed;
/// Turn off adaptive noise reduction
-(void)autoConfigDidClose;

@end


/// Adaptive noise reduction handling class
@interface JLAutoConfigAnc : ECOneToMorePtl

/// State of the device turning adaptive noise reduction on/off
@property (assign,nonatomic)BOOL status;

/// Start device adaptive noise reduction
/// This only enters the command process in which the device starts adapting noise reduction
/// Whether adaptation succeeds must be monitored by adding the protocol JLAutoConfigAncPtl
/**
 interface testView : UIView<JLAutoConfigAncPtl>
 
 @end
 
 -(void)initData{
    JLAutoConfigAnc *anc = [[JLAutoConfigAnc alloc] init];
    [anc addDelegate:self];
 }
 
 -(void)autoConfigDidFailed{
    // Failed to set adaptive noise reduction
 }
 -(void)autoConfigDidSucceed{
    // Adaptive noise reduction was set successfully
 }
 -(void)autoConfigDidClose{
    // Turn off adaptive noise reduction
 }
*/
/// - Parameter manager: manager
-(void)atAncStartAutoConfigWithManager:(JL_ManagerM*)manager;


/// Turn on device adaptive noise reduction
/// The device has a noise reduction algorithm already running by default
/// After turning it on the device enters noise reduction mode without the time for detection and starting adaptation; it takes effect immediately
/// - Parameter result: this calls back the result of the device processing the command
/// - Parameter manager: manager
-(void)atAncOpenAutoConfigResult:(JL_CMD_RESPOND)result Manager:(JL_ManagerM*)manager;

/// User turns off the device's adaptive noise reduction mode algorithm
/// - Parameter result: command processing result; does not mean the command was processed successfully
/// - Parameter manager: manager
-(void)atAncCloseAutoConfigResult:(JL_CMD_RESPOND)result Manager:(JL_ManagerM*)manager;

/// Get whether the device has adaptive noise reduction on
/// - Parameter result: the result here is whether the device actually has it on; no need to get the result from the delegate
/// - Parameter manager: manager
-(void)atAncGetAutoConfigResult:(AutoConfigResult)result Manager:(JL_ManagerM*)manager;

          
@end
          

NS_ASSUME_NONNULL_END
