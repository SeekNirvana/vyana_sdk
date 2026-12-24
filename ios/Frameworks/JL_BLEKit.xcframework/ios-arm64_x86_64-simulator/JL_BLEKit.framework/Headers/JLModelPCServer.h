//
//  JLModelPCServer.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/10/15.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, JLPcServerOpType) {
    /// previous song
    /// Previous track
    JLPcServerOpTypePrevious = 0x00,
    /// next song
    /// Next track
    JLPcServerOpTypeNext = 0x01,
};

/// PC slave mode
@interface JLModelPCServer : NSObject

/// Whether it is playing
@property(nonatomic,assign)BOOL playStatus;

/// Operation type
@property(nonatomic,assign)JLPcServerOpType opType;

-(instancetype)initParseData:(NSData *)data;

/// Update
/// - Parameter data: data
- (void)updateParseData:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
