//
//  DFAudio.h
//  DFUnits
//
//  Created by DFung on 16/1/22.
//  Copyright © 2016 DFung. All rights reserved.
//


/**
 *  Background: data rate (bytes/s) = (sample rate (Hz) * bits per sample (bit) * number of channels) / 8
 */

#import <Foundation/Foundation.h>
#import <AudioUnit/AudioUnit.h>
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>

#include <stdio.h>
#include <stdlib.h>

/**
 *  [DFAudio] state callback
 */
#define kDFAudio_ST     @"NOTE_DFAUDIO_ST"

/**
 *  [DFAudio] playback progress (time)
 */
#define kDFAudio_PG     @"NOTE_DFAUDIO_PG"

/**
 *  [DFAudio] recording data
 */
#define kDFAudio_REC    @"NOTE_DFAUDIO_REC"

typedef enum : NSUInteger {
    DFAudio_ST_STOP,        // Stopped state
    DFAudio_ST_PLAYING,     // Playing state
    DFAudio_ST_PENDING,     // Waiting state
    DFAudio_ST_RECORDING,   // Recording state
} DFAudio_ST;

struct DF_Data
{
    int              size;
    unsigned char    *data;
};

@class DFAudioFormat;
@interface DFAudio : NSObject

#pragma mark Playback
/**
 *  Purpose: initialize [Player]
 *  @param  size    Buffer size
 *  @param  format  (default: sample rate = 8000, bits per sample = 16, channels = 1)
 */
-(void)setPlayerBufferSize:(int32_t)size
                    Format:(DFAudioFormat*)format;
/**
 *  Purpose: input audio data.
 *  @param   data    Audio data
 */
-(void)didPlayerInputBuffer:(NSData*)data;

/**
 Available PCM buffer space.

 @return Size
 */
-(uint32_t)didRingUsable;

/**
 *  Purpose: run [Player]
 */
-(void)didPlayerStart;

/**
 *  Purpose: stop [Player]
 */
-(void)didPlayerStop;

/**
 *  Purpose: close and release [Player]
 */
-(void)didPlayerRelease;


#pragma mark Recording
/**
 *  Purpose: initialize [Recorder]
 *  @param  format  (default: sample rate = 8000, bits per sample = 16, channels = 1)
 *  @tips   Use the [kDFAudio_REC] notification to call back recording data.
 */
-(void)setRecorderFormat:(DFAudioFormat*)format;

/**
 *  Purpose: run [Recorder]
 */
-(void)didRecorderStart;

/**
 *  Purpose: stop [Recorder]
 */
-(void)didRecorderStop;

/**
 *  Purpose: finish [Recorder]
 */
-(void)didRecorderFinished;

/**
 *  Purpose: close and release [Recorder]
 */
-(void)didRecorderRelease;



#pragma mark PCM <-> WAV conversion
/**
 *  Purpose: convert wav to pcm
 */
+(NSString*)wavToPcm:(NSString*)wavPath;

/**
 *  Purpose: convert pcm to Wav
 */
+(NSString*)pcmToWav:(NSString*)pcmPath Format:(DFAudioFormat*)format;

#pragma mark Set PCM parameters
+(void)setPcmFormat:(DFAudioFormat *)format;

#pragma mark Detect the volume (decibels) of PCM data
+(double)checkPcmDB:(NSData*)pcmData;


#pragma mark super vad
/**
 *  return
 *  --> 0 : vad prepare.
 *  --> 1 : vad start.
 *  --> 2 : vad end.
 */
+(int)vadPcm:(NSData*)pcm MinDB:(float)db;

#pragma mark super vad + path
/**
 *  return
 *  --> 0 : vad prepare.
 *  --> 1 : vad start.
 *  --> 2 : vad end. (path is then the sentence segment path)
 */
+(int)vadPcm:(NSData*)pcm MinDB:(float)db Path:(NSString*)path;

/**
 *  clean vad cache
 */
+(void)vadClean;

@end


@interface DFAudioFormat : NSObject
@property(nonatomic,assign)Float64 mSampleRate;
@property(nonatomic,assign)UInt32  mBitsPerChannel;
@property(nonatomic,assign)UInt32  mChannelsPerFrame;
@property(nonatomic,assign)AudioFormatID mFormatID;

@end



