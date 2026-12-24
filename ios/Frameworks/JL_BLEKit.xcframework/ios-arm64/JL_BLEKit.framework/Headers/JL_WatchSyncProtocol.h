//
//  JL_WatchSyncProtocol.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/27.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "JL_SDM_Header.h"
#import "JL_EntityM.h"

#ifndef JL_WatchSyncProtocol_h
#define JL_WatchSyncProtocol_h

@protocol JLWearSyncProtocol <NSObject>

@optional
/// Sport information return
/// @param model sport information object
/// @param entity device entity
-(void)jlWearSyncSportInfo:(JLWearSyncInfoModel *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;

/// Content returned when sport ends
/// @param model information object for the end time interval
/// @param entity device entity
-(void)jlWearSyncStopMotion:(JLWearSyncFinishModel *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;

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
-(void)jlWearSyncRealTimeData:(JLWearSyncRealTimeModel *_Nonnull)model With:(JL_EntityM *_Nonnull)entity;

@end

#endif /* JL_WatchSyncProtocol_h */
