//
//  JL_BatchManger.h
//  JL_BLEKit
//
//  Created by Li Fang on 2021/12/21.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_BatchType) {
    /// Start
    BatchType_Begin =  0x00,
    /// End
    BatchType_Finish = 0x80,
    /// Cancel
    BatchType_Cancel = 0x81,
};

typedef NS_ENUM(NSUInteger, JL_BatchOptionType) {
    /// Format operation
    BatchOption_Format = 0x00,
    ///  Unknown operation
    BatchOption_unKnow = 0xFF,
};

@interface JL_BatchManger : JL_FunctionBaseManager

#pragma mark ---> Batch operation command
typedef void(^JL_BATCH_BK)(uint8_t flag);
/**
 @param type      0x00: start 0x80: end 0x81: end
 @param array    @[@(JL_BatchOptionType)], 0x00 means the format operation.
 @param result  operation callback 0x00: success 0x01: failure
 */
-(void)cmdBatchType:(JL_BatchType)type
         Operations:(NSArray<NSNumber *>*)array
             Result:(JL_BATCH_BK __nullable)result;

@end

NS_ASSUME_NONNULL_END
