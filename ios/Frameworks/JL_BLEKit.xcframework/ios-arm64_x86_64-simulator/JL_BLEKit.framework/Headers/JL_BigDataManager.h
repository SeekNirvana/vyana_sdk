//
//  JL_BigDataManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2022/12/7.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/JL_FunctionBaseManager.h>

NS_ASSUME_NONNULL_BEGIN


@class JL_BigData;

typedef NS_ENUM(UInt8, JL_BigDataStatus) {
    JL_BigDataStatusSendSuccess               = 0,        // Success
    JL_BigDataStatusSendFailCRC               = 1,        // CRC check failed
    JL_BigDataStatusSendFailSEQ               = 2,        // Wrong SEQ
    JL_BigDataStatusSendFailFormat            = 3,        // Data type not supported
    JL_BigDataStatusSendFailWay               = 4,        // Transfer method not supported
    JL_BigDataStatusSendFailOutOfRange        = 5,        // Data length out of range
    JL_BigDataStatusSendFailWrite             = 6,        // Failed to write data
    JL_BigDataStatusSendFailMissingParameter  = 7,        // Missing configuration parameter
    JL_BigDataStatusSendFailCmd               = 8,        // Command error
    JL_BigDataStatusSendFailTimeout           = 9,        // Timeout
    JL_BigDataStatusGet                       = 10,       // Data received
    JL_BigDataStatusSendFailUnknown           = 0xff,     // Unknown error
};
typedef void(^JL_BIGDATA_RT)(JL_BigData *bigData);

@interface JL_BigDataManager : JL_FunctionBaseManager

// Set up big data listening (receives Ali data, must be placed in a singleton class!!!)
-(void)cmdBigDataMonitor:(JL_BIGDATA_RT)result;

// Send big data
-(void)cmdInputBigData:(JL_BigData*)data;

@end

@interface JL_BigData : NSObject
@property(nonatomic,assign)JL_BigDataStatus mResult;
@property(nonatomic,assign)NSInteger        mIndex;

/// 0: raw data
/// 1: Alibaba Cloud data
/// 2: RTC data
/// 3: AI cloud
/// 4: TTS speech synthesis
/// 5: platform API authentication info
@property(nonatomic,assign)uint8_t          mType;
@property(nonatomic,assign)uint8_t          mVersion;
@property(nonatomic,strong)NSData           *mData;
@end

NS_ASSUME_NONNULL_END
