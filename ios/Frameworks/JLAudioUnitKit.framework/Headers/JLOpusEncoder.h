//
//  JLOpusEncoder.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2024/11/14.
//  Copyright © 2024 ZhuHai JieLi Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JLAudioUnitKit/JLOpusFormat.h>

NS_ASSUME_NONNULL_BEGIN
@class JLOpusEncoder;

/// Opus encoding delegate
@protocol JLOpusEncoderDelegate <NSObject>

/// PCM data encoding
/// - Parameters:
///   - encoder: the encoder
///   - data: opus data
///   - error: error information
-(void)opusEncoder:(JLOpusEncoder *)encoder Data:(NSData* _Nullable)data error:(NSError* _Nullable)error;

@end

typedef void(^JLOpusEncoderConvertBlock)(NSString *_Nullable pcmPath,NSError *_Nullable error);

/// Opus encoding
@interface JLOpusEncoder : NSObject

/// Audio format
@property (nonatomic, strong) JLOpusFormat *opusFormat;

/// Delegate
@property (nonatomic, weak) id<JLOpusEncoderDelegate> delegate;

-(instancetype)init NS_UNAVAILABLE;

/// Initialize
/// - Parameters:
///   - format: audio format
///   - delegate: the delegate
-(instancetype)initFormat:(JLOpusFormat *)format delegate:(id<JLOpusEncoderDelegate>)delegate;

/// PCM data
/// - Parameter data: PCM data
-(void)opusEncodeData:(NSData *)data;

/// Convert a PCM file into an Opus file
/// - Parameters:
///   - pcmPath: path where the PCM file is stored
///   - outPut: file output path
///   - result: result callback
-(void)opusEncodeFile:(NSString *)pcmPath outPut:(NSString *_Nullable)outPut Resoult:(JLOpusEncoderConvertBlock _Nullable)result;

/// Release
-(void)opusOnRelease;

@end

NS_ASSUME_NONNULL_END
