//
//  JLWearSync.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/26.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JL_RCSP.h"
#import "JLWatchEnum.h"
#import "JL_EntityM.h"
#import "JL_SDM_Header.h"
#import "JL_WatchSyncProtocol.h"


NS_ASSUME_NONNULL_BEGIN

/// Wearable device status synchronization commands
@interface JLWearSync : NSObject

+(instancetype)share;

/// Add a protocol response
/// @param delegate object
-(void)addProtocol:(id<JLWearSyncProtocol>)delegate;

/// Remove a protocol response
/// @param delegate object
-(void)removeProtocol:(id<JLWearSyncProtocol>)delegate;

/// Read sport information
/// @param entity device entity
/// @param block JLWearSyncInfoModel callback
/// The callback of this command is delivered through the JLWearSyncProtocol protocol
///-(void)jlWearSyncSportInfo:(JLWearSyncInfoModel *_Nonnull)model;
-(void)w_requireSportInfoWith:(JL_EntityM *)entity Block:(JL_CB_SyncSportInfo _Nullable)block;

/// Start sport command
/// @param type sport type
///        0x00 : non-sport mode
///        0x01 : outdoor running
///        0x02 : indoor running
/// @param entity device entity
/// @param block callback for whether the command succeeded
-(void)w_SportStart:(uint8_t)type With:(JL_EntityM *)entity Block:(JL_CB_Status _Nullable)block;

/// End sport command
/// @param entity device entity
/// The callback of this command is delivered through the JLWearSyncProtocol protocol
///-(void)jlWearSyncStopMotion:(JLWearSyncFinishModel *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;
-(void)w_SportFinishWith:(JL_EntityM*)entity;

/// Pause sport command
/// @param entity device entity
/// @param block callback for whether the command succeeded
-(void)w_SportPauseWith:(JL_EntityM*)entity Block:(JL_CB_Status _Nullable)block;

/// Resume sport command
/// @param entity device entity
/// @param block callback for whether the command succeeded
-(void)w_SportContinueWith:(JL_EntityM*)entity Block:(JL_CB_Status _Nullable)block;

/// Read real-time sport data
/// @param entity device entity
/// The callback of this command is delivered through the JLWearSyncProtocol protocol
-(void)w_requireRealTimeSportInfoWith:(JL_EntityM *)entity;

/// Set the time interval for getting real-time data
/// @param interval time interval, unit: ms
/// @param entity device entity
-(void)pr_setTimeInterval:(UInt16)interval With:(JL_EntityM *)entity;

@end

NS_ASSUME_NONNULL_END
