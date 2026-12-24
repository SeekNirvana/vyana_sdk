//
//  JLModelSmartPickFree.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/9/12.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;
@class JLModelSmartPickFree;

@protocol JLModelSmartPickFreeDelegate <NSObject>

-(void)smartPickFreeGetInfo:(JLModelSmartPickFree *)model;

@end

/// Manager class for earphones with smart hands-free (no removal needed)
@interface JLModelSmartPickFree : NSObject

/// Version number
@property(nonatomic,assign)uint8_t version;

/// Function type
/// 0x00: set the switch only
/// 0x01: set the sensitivity only
/// 0x02: set the auto-off time after activation only
/// 0xff: get all parameters only
@property(nonatomic,assign)uint8_t funcType;

/// Function switch
/// This property must be set when the function type funcType is 0x00
/// When the function type funcType is 0xFF, this property is the function switch state on the device
@property(nonatomic,assign)BOOL funcStatus;

/// Sensitivity
/// This property must be set when the function type funcType is 0x01
/// When the function type funcType is 0xFF, this property is the sensitivity on the device
/// 0x00: high sensitivity
/// 0x01: low sensitivity
@property(nonatomic,assign)uint8_t senivitiy;

/// Auto-off time after activation
/// The time that must be set for this property when the function type funcType is 0x02
/// When the function type funcType is 0xFF, this property is the auto-off time after activation on the device
/// 0x00: do not turn off automatically;
/// 0x01: short (5s);
/// 0x02: standard (15s);
/// 0x03: long (30s);
@property(nonatomic,assign)uint8_t autoInterval;


@property(nonatomic,weak)id<JLModelSmartPickFreeDelegate> delegate;

/// Set the smart hands-free function switch
/// - Parameters:
///   - manager: device object
///   - status: switch
///   - result: result callback
-(void)smartPickFreeSetOn:(JL_ManagerM *)manager st:(BOOL)status Result:(JL_CMD_RESPOND)result;

/// Set the smart hands-free sensitivity
/// - Parameters:
///   - manager: device object
///   - senivitiy: sensitivity
///      0x00: high sensitivity
///      0x01: low sensitivity
///   - result: result callback
-(void)smartPickFreeSetSenivitiy:(JL_ManagerM *)manager Senivitiy:(uint8_t)senivitiy Result:(JL_CMD_RESPOND)result;

/// Set the smart hands-free auto-off time after activation
/// - Parameters:
///   - manager: device object
///   - interval: auto-off time after activation
///     0x01: short (5s);
///     0x02: standard (15s);
///     0x03: long (30s);
///   - result: result callback
-(void)smartPickFreeSetAutoInterval:(JL_ManagerM *)manager Interval:(uint8_t)interval Result:(JL_CMD_RESPOND)result;


/// Query the device status
/// - Parameter manager: device object
-(void)smartPickFreeGet:(JL_ManagerM *)manager;

@end

NS_ASSUME_NONNULL_END
