//
//  JLWearSyncFinishModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/27.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLWatchEnum.h"
NS_ASSUME_NONNULL_BEGIN


@interface JLWearSyncFinishDataModel:NSObject

@property(nonatomic,strong)NSData *basicData;

@end


@interface JLWatchExerciseIntens:NSObject

/// Exercise intensity type
@property(nonatomic,assign)WatchExerciseIntensityType type;

/// Duration
@property(nonatomic,assign)UInt32 duration;

@end

@interface JLWearSyncFinishModel : JLWearSyncFinishDataModel

/// End time
@property(nonatomic,strong)NSDate *endTime;

/// Sport recovery time
/// Format : hour : min
@property(nonatomic,strong)NSString *recyleTime;

/// Sport record file ID
@property(nonatomic,assign)UInt16 sportId;

/// Sport record file size
@property(nonatomic,assign)UInt16 fileSize;

/// Exercise intensity type array
@property(nonatomic,strong)NSArray <JLWatchExerciseIntens *> *durationArray;


+(JLWearSyncFinishModel *)initWithData:(NSData*)data;

@end

NS_ASSUME_NONNULL_END
