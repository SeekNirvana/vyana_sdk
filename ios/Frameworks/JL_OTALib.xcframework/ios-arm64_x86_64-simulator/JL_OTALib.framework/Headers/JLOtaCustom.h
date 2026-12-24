//
//  JLOtaCustom.h
//  JL_OTALib
//
//  Created by EzioChan on 2025/4/17.
//  Copyright © 2025 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@class JL_OTAManager;

/// Custom command object
@interface JLOtaCustomData : NSObject

/// Whether a reply is required
@property (nonatomic, assign) BOOL needResponse;

/// Data
@property (nonatomic, strong) NSData *data;

/// Reply data SN
@property (nonatomic, assign) uint8_t sn;

@end


/// Custom command callback
@protocol JLOtaCustomDelegate <NSObject>

/// Custom command callback
/// - Parameter data: Custom command object
-(void)otaCustomReceiveData:(JLOtaCustomData *)data;

@end

/// Custom command
@interface JLOtaCustom : NSObject

/// Custom command
/// - Parameters:
///   - delegate: Delegate callback
///   - manager: Upgrade object
-(instancetype)initWithDelegate:(id<JLOtaCustomDelegate>)delegate OtaManager:(JL_OTAManager *)manager;

/// Send custom command
/// - Parameters:
///   - data: Data to send
///   - need: Whether reply content is required
///   - result: Command reply result
- (void)cmdSendCommandData:(NSData *)data needResponse:(BOOL)need Result:(void(^)(NSData * __nullable response, NSError * __nullable error)) result;

/// Reply to custom command
/// - Parameters:
///   - data: Reply data
///   - sn: Reply SN
- (void)cmdResponseData:(NSData *)data sn:(uint8_t)sn;

@end

NS_ASSUME_NONNULL_END
