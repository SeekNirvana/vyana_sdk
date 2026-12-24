//
//  JLModelSceneNoiseReduction.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/9/13.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/JLCmdBasic.h>

NS_ASSUME_NONNULL_BEGIN
@class JLModelSceneNoiseReduction;

@protocol JLModelSceneNoiseReductionDelegate <NSObject>

-(void)sceneNoiseReductionGetInfo:(JLModelSceneNoiseReduction *)model;

@end

typedef void(^JLSceneNoiseReductionBlock)(JLModelSceneNoiseReduction *model);

/// TWS scene noise reduction
@interface JLModelSceneNoiseReduction : JLCmdBasic

/// Version number
@property(nonatomic,assign)uint8_t version;

/// Scene noise reduction mode:
/// 0x00: smart
/// 0x01: light
/// 0x02: balanced
/// 0x03: deep
@property(nonatomic,assign)uint8_t scene;

@property(nonatomic,weak)id<JLModelSceneNoiseReductionDelegate> delegate;

/// Get the device scene noise reduction
/// - Parameter manager: device object
-(void)sceneNoiseStatusGet:(JL_ManagerM *)manager Result:(JLSceneNoiseReductionBlock)block;

/// Set the device scene noise reduction
/// - Parameters:
///   - manager: device object
///   - scene: scene noise reduction
///   - result: callback
-(void)sceneNoiseStatusSet:(JL_ManagerM *)manager Scene:(uint8_t)scene Result:(JL_CMD_RESPOND)result;


@end

NS_ASSUME_NONNULL_END
