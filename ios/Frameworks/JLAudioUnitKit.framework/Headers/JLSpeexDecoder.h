//
//  JLSpeexUnit.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2024/11/14.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@class JLSpeexDecoder;

@protocol JLSpeexDelegate <NSObject>

/// Speex data decoding
/// - Parameters:
///   - decoder: the decoder
///   - data: PCM data
///   - error: error information
- (void)speexDecoder:(JLSpeexDecoder *)decoder Data:(NSData* _Nullable)data error:(NSError* _Nullable)error;

@end

typedef void(^JLSpeexConvertBlock)(NSString *_Nullable pcmPath,NSError *_Nullable error);

/// Speex data decoding
@interface JLSpeexDecoder : NSObject

-(instancetype)init NS_UNAVAILABLE;

/// Initialize
/// - Parameter delegate: delegate
-(instancetype)initWithDelegate:(id<JLSpeexDelegate>)delegate;

/// Delegate
@property (nonatomic, weak) id<JLSpeexDelegate> delegate;

/// Input Speex data
/// - Parameter data: Speex data
-(void)speexInputData:(NSData*)data;

/// Convert Speex to PCM
/// - Parameters:
///   - filePath: Speex path
///   - opPath: output path
///   - result: result callback
-(void)speexConvertToPcm:(NSString *)filePath outPutFilePath:(NSString * _Nullable)opPath Result:(JLSpeexConvertBlock)result;

/// Release the object
-(void)speexOnRelease;

@end

NS_ASSUME_NONNULL_END
