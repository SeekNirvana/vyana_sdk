//
//  JLPcmToWav.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2025/4/15.
//  Copyright © 2025 ZhuHai JieLi Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// PCM to WAV
@interface JLPcmToWav : NSObject

#pragma mark - Streaming encoding interface

/// Initialize the streaming encoder
/// @param outputPath Output file path
/// @param sampleRate Sample rate (e.g. 16000)
/// @param numChannels Number of channels (1 or 2)
/// @param bitsPerSample Bit depth (16)
- (instancetype)initWithOutputPath:(NSString *)outputPath
                       sampleRate:(uint32_t)sampleRate
                     numChannels:(uint16_t)numChannels
                  bitsPerSample:(uint16_t)bitsPerSample;

/// Append PCM data (the data format must match the initialization parameters)
/// @param pcmData PCM data block
/// @param error Error information
- (BOOL)appendPCMData:(NSData *)pcmData error:(NSError **)error;

/// Finish encoding and close the file (must be called to update the WAV header)
/// @param error Error information
- (BOOL)finishWithError:(NSError **)error;

#pragma mark - One-shot encoding interface (convenience method)

/// Convert PCM data into a WAV file in one go
/// @param pcmData PCM data block
/// @param outputPath Output file path
/// @param sampleRate Sample rate (e.g. 16000)
/// @param numChannels Number of channels (1 or 2)
/// @param bitsPerSample Bit depth (16)
/// @param error Error information
+ (BOOL)convertPCMData:(NSData *)pcmData
            toWAVFile:(NSString *)outputPath
           sampleRate:(uint32_t)sampleRate
         numChannels:(uint16_t)numChannels
      bitsPerSample:(uint16_t)bitsPerSample
              error:(NSError **)error;

@end

NS_ASSUME_NONNULL_END
