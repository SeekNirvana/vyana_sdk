//
//  JLTranslateAudio.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/12/31.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLModel_SPEEX.h"

NS_ASSUME_NONNULL_BEGIN

/// Audio type
typedef NS_ENUM(NSUInteger, JLTranslateAudioSourceType) {
    /// Audio file
    JLTranslateAudioTypeFile = 0,
    /// Device microphone
    JLTranslateAudioTypeDeviceMic = 1,
    /// Phone microphone
    JLTranslateAudioTypePhoneMic = 2,
    /// eSCO uplink
    JLTranslateAudioTypeESCOUp = 3,
    /// eSCO downlink
    JLTranslateAudioTypeESCODown = 4,
    /// A2DP
    JLTranslateAudioTypeA2DP = 5
};

/// Translation audio
@interface JLTranslateAudio : NSObject <NSCopying>

/// Source type
@property (assign, nonatomic) JLTranslateAudioSourceType sourceType;

/// Audio data type
@property (assign, nonatomic) JL_SpeakDataType audioType;

/// Packet count, in descending order, 0 is the end packet
@property (assign, nonatomic) int count;

/// CRC of the audio data
@property (assign, nonatomic) uint16_t crc;

/// Data length
@property (assign, nonatomic) int len;

/// Audio data
@property (strong, nonatomic) NSData *data;

+(JLTranslateAudio *)beObjc:(NSData *)data;

-(NSData *)toData;



@end

NS_ASSUME_NONNULL_END
