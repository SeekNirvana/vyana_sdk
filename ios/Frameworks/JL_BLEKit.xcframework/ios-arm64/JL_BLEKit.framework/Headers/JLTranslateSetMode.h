//
//  JLTranslateSetMode.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/12/31.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLModel_SPEEX.h"

NS_ASSUME_NONNULL_BEGIN

/// Translation mode
typedef NS_ENUM(NSUInteger, JLTranslateSetModeType) {
    /// Idle
    JLTranslateSetModeTypeIdle = 0x00,
    /// Recording only
    JLTranslateSetModeTypeOnlyRecord = 0x01,
    /// Recording translation
    JLTranslateSetModeTypeRecordTranslate = 0x02,
    /// Call translation
    JLTranslateSetModeTypeCallTranslate = 0x03,
    /// Audio translation
    JLTranslateSetModeTypeAudioTranslate = 0x04,
    /// Face-to-face translation
    JLTranslateSetModeTypeFaceToFaceTranslate = 0x05
};

/// Recording strategy
typedef NS_ENUM(NSInteger, JLTranslateRecordType) {
    /// Record on the phone
    JLTranslateRecordByPhone = 0x00,
    /// Record on the device
    JLTranslateRecordByDevice = 0x01
};

/// Translation mode
@interface JLTranslateSetMode : NSObject

/// Translation mode
/// default is JLTranslateSetModeTypeIdle
@property (nonatomic, assign) JLTranslateSetModeType modeType;

/// Audio data type
/// default is JL_SpeakDataTypeOPUS
@property (nonatomic, assign) JL_SpeakDataType dataType;

/// Audio channel
/// Default is 1
@property (nonatomic, assign) NSInteger channel;

/// Sample rate
/// Default is 16000
@property (nonatomic, assign) NSInteger sampleRate;

+(JLTranslateSetMode *)beObjc:(NSData *)data;

-(NSData *)toData;

@end

NS_ASSUME_NONNULL_END
