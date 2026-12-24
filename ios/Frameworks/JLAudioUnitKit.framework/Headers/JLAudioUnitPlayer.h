//
//  JLAudioUnitPlayer.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2025/4/16.
//  Copyright © 2025 ZhuHai JieLi Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AudioToolbox/AudioToolbox.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, JLAudioUnitPlayerType) {
    JLAudioUnitPlayerTypeFile,   // Supports file formats such as MP3/WAV/AAC (AVAudioPlayer)
    JLAudioUnitPlayerTypePCM      // Supports PCM streaming playback (Audio Queue)
};

@class JLAudioUnitPlayer;

@protocol JLAudioPlayerDelegate <NSObject>
@optional
// Playback progress update (seconds)
- (void)audioPlayer:(JLAudioUnitPlayer *)player didUpdateProgress:(NSTimeInterval)currentTime duration:(NSTimeInterval)duration;
// Playback finished
- (void)audioPlayerDidFinishPlaying:(JLAudioUnitPlayer *)player;
// Playback error
- (void)audioPlayer:(JLAudioUnitPlayer *)player didFailWithError:(NSError *)error;
@end

@interface JLAudioUnitPlayer : NSObject

@property (nonatomic, weak) id<JLAudioPlayerDelegate> delegate;
@property (nonatomic, readonly) NSTimeInterval duration;  // Total duration (valid in file mode)
@property (nonatomic, readonly) NSTimeInterval currentTime;
@property (nonatomic, readonly) BOOL isPlaying;

#pragma mark - Initialization methods

/// Initialize file playback (MP3/WAV/AAC)
- (instancetype)initWithAudioFile:(NSString *)filePath;

/// Initialize PCM stream playback (the format must be specified)
- (instancetype)initWithPCMFormat:(AudioStreamBasicDescription)format;

#pragma mark - Playback control
- (void)play;
- (void)pause;
- (void)stop;
- (void)seekToTime:(NSTimeInterval)time; // Valid in file mode only

#pragma mark - PCM streaming input (valid in PCM mode only)
- (void)appendPCMData:(NSData *)pcmData;
- (void)endPCMStream; // End PCM stream input

@end

NS_ASSUME_NONNULL_END
