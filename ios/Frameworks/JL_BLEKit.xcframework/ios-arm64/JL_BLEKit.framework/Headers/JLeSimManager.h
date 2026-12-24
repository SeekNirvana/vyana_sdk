//
//  JLeSimManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/12/4.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;

@protocol JLEsimFinishDelegate <NSObject>

/// Device pushes esim information content
/// - Parameters:
///   - version: Version
///   - data: Content
-(void)jlEsimDidGetData:(uint8_t)version ESimData:(NSData *)data;

@end

typedef void(^JLESimFinishBlock)(NSError * _Nullable err);

/// esim information interaction class
@interface JLeSimManager : NSObject

@property(nonatomic,assign)id<JLEsimFinishDelegate> delegate;

/// Send esim information to the device
/// - Parameters:
///   - mgr: device
///   - data: esim information
///   - block: Completion callback
-(void)sendToDev:(JL_ManagerM *)mgr Data:(NSData *)data Result:(JLESimFinishBlock)block;

@end

NS_ASSUME_NONNULL_END
