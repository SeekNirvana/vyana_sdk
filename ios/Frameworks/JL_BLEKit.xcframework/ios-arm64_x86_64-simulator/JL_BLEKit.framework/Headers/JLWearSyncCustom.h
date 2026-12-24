//
//  JLWearSyncCustom.h
//  JL_BLEKit
//
//  Created by EzioChan on 2022/4/13.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JL_RCSP.h"
#import "JL_EntityM.h"
#import "JL_SDM_Header.h"



NS_ASSUME_NONNULL_BEGIN

@protocol JLWearSyncCustomPtl <NSObject>

/// Sport information return
/// @param model sport information object
/// @param entity device entity
-(void)jlWearSyncSportInfo:(JLWearSyncDataModel *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;

/// Content returned when sport ends
/// @param model information object for the end time interval
/// @param entity device entity
-(void)jlWearSyncStopMotion:(JLWearSyncFinishDataModel *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;

/// Message returned when sport starts
/// @param entity device entity
-(void)jlWearSyncStartMotionWith:(JL_EntityM *_Nonnull)entity;

/// Pause sport
/// @param entity device entity
-(void)jlWearSyncStatusPauseWith:(JL_EntityM *_Nonnull)entity;

/// Resume sport
/// @param entity device entity
-(void)jlWearSyncStatusContiuneWith:(JL_EntityM *_Nonnull)entity;

/// Real-time data callback
/// @param model real-time data model
/// @param entity device entity
-(void)jlWearSyncRealTimeData:(JLWearSyncRealTimeData *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;

@end



@interface JLWearSyncCustom : NSObject

@property(nonatomic,weak)id<JLWearSyncCustomPtl> delegate;

/// Read sport information
/// @param entity device entity
/// @param block JLWearSyncInfoModel callback
/// The callback of this command is delivered through the JLWearSyncProtocol protocol
///-(void)jlWearSyncSportInfo:(JLWearSyncInfoModel *_Nonnull)model;
-(void)w_requireSportInfoWith:(JL_EntityM *)entity Block:(JL_CB_SyncSportDataInfo _Nullable)block;

/// Start sport command
/// @param type sport type
/// @param entity device entity
/// @param block callback for whether the command succeeded
-(void)w_SportStart:(UInt8)type With:(JL_EntityM *)entity Block:(JL_CB_Status _Nullable)block;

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
