//
//  JLOpusOptions.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2024/11/14.
//  Copyright © 2024 ZhuHai JieLi Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#define OPUS_JL_MAX_FRAME_SIZE 48000 * 2
#define OPUS_JL_MAX_PACKET_SIZE 1500


@interface JLOpusFormat : NSObject

/// Sample rate
@property (nonatomic, assign) int sampleRate;

/// Mono/stereo
@property (nonatomic, assign) int channels;

/// Frame length, 20ms default
@property (nonatomic, assign) int frameDuration;

/// BitRate
@property (nonatomic, assign) int bitRate;

/// Data frame size
@property (nonatomic, assign, readonly) int frameSize;

/// Data size
@property (nonatomic, assign) int dataSize;

/// Whether a data header is included
@property (nonatomic, assign) BOOL hasDataHeader;

-(instancetype)init NS_UNAVAILABLE;

/// Default configuration
/// sampleRate: 16000
/// channels: 1
/// frameDuration: 20
/// dataSize: 40
/// frameSize: 320
/// hasDataHeader: YES
+(JLOpusFormat*)defaultFormats;

@end

NS_ASSUME_NONNULL_END
