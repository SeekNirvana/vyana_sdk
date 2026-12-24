//
//  JLWearSyncInfoModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/10/27.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLWatchEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface JLWearSyncDataModel : NSObject

/// Base return object
@property(nonatomic,strong)NSData *basicData;

@end


@interface JLWearSyncInfoModel : JLWearSyncDataModel

/// Sport mode type
/// 0x00 non-sport mode
/// 0x01 outdoor running
/// 0x02 indoor running
@property(nonatomic,assign)uint8_t sportType;

/// Sport status
@property(nonatomic,assign)WatchSportStatus status;

/// Sport Id
@property(nonatomic,assign)double sportID;

/// Whether the device includes GPS
@property(nonatomic,assign)BOOL  hasGPS;

/// Heart rate mode
@property(nonatomic,assign)WatchHeartRateType heartRateType;

/// Suggested interval for reading real-time data, unit: ms
@property(nonatomic,assign)UInt16   interval;

/// Initialize a sport information object from the data returned by the device
/// @param data data returned by the device
+(JLWearSyncInfoModel *)initWithData:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
