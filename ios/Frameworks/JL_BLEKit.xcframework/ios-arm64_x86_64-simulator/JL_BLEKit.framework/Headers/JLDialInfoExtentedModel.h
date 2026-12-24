//
//  JLDialInfoExtentedModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/2/20.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;

/// Device watch face extension information
/// device dial information extended model
@interface JLDialInfoExtentedModel : NSObject


/// Screen shape
/// shape of screen
/// Default shape 0x01
/// default 0x01 circular
/// 0x01 - circular
/// 0x02 - rectangle
/// 0x03 - rounded rectangle
@property(nonatomic, assign) uint8_t shape;


/// Circle radius
/// radius of circle
@property(nonatomic, assign) CGFloat radius;

/// Background color
/// background color
/// default is clean color
@property(nonatomic, strong) UIColor *backgroundColor;

/// Screen size
/// The default value of this item is (240 * 240)
/// default is (240 * 240)
/// device screen sice
@property(nonatomic, assign) CGSize size;


/// Initialize
/// initialize
/// - Parameter data: data
/// - Returns: instance
-(instancetype)initWithData:(NSData *)data Manager:(JL_ManagerM*)manager;

@end

NS_ASSUME_NONNULL_END
