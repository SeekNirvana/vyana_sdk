//
//  JLSpdifPCManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/10/15.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/ECOneToMorePtl.h>
#import <JL_BLEKit/JLModelSpdif.h>
#import <JL_BLEKit/JLModelPCServer.h>
#import <JL_BLEKit/JL_ManagerM.h>

NS_ASSUME_NONNULL_BEGIN

@protocol JLSpdifPCProtocol <NSObject>

/// Update the SPDIF mode
/// - Parameter spdifModel: SPDIF mode
-(void)updateSpdifModel:(JLModelSpdif *)spdifModel;

/// Update the PC slave mode
/// - Parameter pcServerModel: PC Server
-(void)updatePcServerModel:(JLModelPCServer *)pcServerModel;

@end

/// SPDIF and PC slave mode management
@interface JLSpdifPCManager : ECOneToMorePtl

/// SPDIF mode information
@property(nonatomic,strong)JLModelSpdif *spdifModel;

/// PC slave mode information
@property(nonatomic,strong)JLModelPCServer *pcServerModel;


/// Get the state of the SPDIF mode
/// - Parameter manager: device object
/// - Parameter callBack: callback
-(void)getSpdifStatus:(JL_ManagerM *)manager callBack:(JL_CMD_RESPOND)callBack;

/// Get the state of the PC slave mode
/// - Parameter manager: device object
/// - Parameter callBack: callback
-(void)getPcServerStatus:(JL_ManagerM *)manager callBack: (JL_CMD_RESPOND)callBack;

/// Set the playback state of the SPDIF mode
/// - Parameter status: playback state
/// - Parameter manager: device object
/// - Parameter callBack: callback
-(void)setSpdifPlayStatus:(BOOL)status Manager:(JL_ManagerM *)manager callBack:(JL_CMD_RESPOND)callBack;

/// Set the audio source of the SPDIF mode
/// - Parameter type: audio source type
/// - Parameter manager: device object
/// - Parameter callBack: callback
-(void)setSpdifAction:(JLSpdifAudioType)type Manager:(JL_ManagerM *)manager callBack:(JL_CMD_RESPOND)callBack;

/// Set the playback state of the PC slave mode
/// - Parameter status: playback state
/// - Parameter manager: device object
/// - Parameter callBack: callback
-(void)setPcServerPlayStatus:(BOOL)status Manager:(JL_ManagerM *)manager callBack:(JL_CMD_RESPOND)callBack;

/// Set the operation type of the PC slave mode
/// - Parameter type: operation type
/// - Parameter manager: device object
/// - Parameter callBack: callback
-(void)setPcServerAction:(JLPcServerOpType)type Manager:(JL_ManagerM *)manager callBack:(JL_CMD_RESPOND)callBack;

@end

NS_ASSUME_NONNULL_END
