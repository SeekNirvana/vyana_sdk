//
//  JLOpusDecoder.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2024/11/14.
//  Copyright © 2024 ZhuHai JieLi Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JLAudioUnitKit/JLOpusFormat.h>

NS_ASSUME_NONNULL_BEGIN
@class JLOpusDecoder;

/// Opus decoding delegate
@protocol JLOpusDecoderDelegate <NSObject>

/// Opus data decoding
/// - Parameters:
///   - decoder: the decoder
///   - data: pcm data
///   - error: error information
-(void)opusDecoder:(JLOpusDecoder *)decoder Data:(NSData* _Nullable)data error:(NSError* _Nullable)error;

@end

typedef void(^JLOpusDecoderConvertBlock)(NSString *_Nullable pcmPath,NSError *_Nullable error);

/// Opus decoding
@interface JLOpusDecoder : NSObject

/// Data format parameters
@property (nonatomic, strong) JLOpusFormat *opusFormat;

/// Delegate
@property(nonatomic, weak) id<JLOpusDecoderDelegate> delegate;

- (instancetype)init NS_UNAVAILABLE;

/// Initialize
/// - Parameters:
///   - format: decoding format
///   - delegate: the delegate
- (instancetype)initDecoder:(JLOpusFormat *)format delegate:(id<JLOpusDecoderDelegate>)delegate;

/// Reset the decoding format
/// - Parameter format: decoding format
-(void)resetOpusFramet:(JLOpusFormat *)format;

/// Input Opus data
/// - Parameter data: Opus data
-(void)opusDecoderInputData:(NSData *)data;

/// Decode a file
/// - Parameters:
///   - input: opus file
///   - outPut: output path
///   - result: result callback
-(void)opusDecodeFile:(NSString *)input outPut:(NSString *_Nullable)outPut Resoult:(JLOpusDecoderConvertBlock _Nullable)result;

/// Release
-(void)opusOnRelease;

@end

NS_ASSUME_NONNULL_END
