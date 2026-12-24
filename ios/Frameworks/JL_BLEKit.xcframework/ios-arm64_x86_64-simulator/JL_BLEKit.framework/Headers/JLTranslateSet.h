//
//  JLTranslateSet.h
//  JL_BLEKit
//
//  Created by EzioChan on 2024/12/31.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/ECOneToMorePtl.h>
#import <JL_BLEKit/JLTranslateAudio.h>

NS_ASSUME_NONNULL_BEGIN
@class JLTranslateSetMode;

/// Translation setting result
typedef NS_ENUM(NSUInteger, JLTranslateSetResultType) {
    /// Success
    JLTranslateSetResultTypeSuccess = 0x00,
    /// Same mode
    JLTranslateSetResultTypeSameMode = 0x01,
    /// Parameter error
    JLTranslateSetResultTypeParamErr = 0x02,
    /// In a call
    JLTranslateSetResultTypeCall = 0x03,
    /// Audio is playing
    JLTranslateSetResultTypeAudioPlaying = 0x04,
    /// System busy
    JLTranslateSetResultTypeBusy = 0x05,
    /// Operation failed
    JLTranslateSetResultTypeFail = 0x06
};

@protocol JLTranslateSetDelegate <NSObject>

/// Translation mode notification
/// - Parameter mode: translation mode
-(void)translateNotifyMode:(JLTranslateSetMode *)mode;

/// Translation audio notification
/// - Parameter mode: translation audio
-(void)translateReceiveAudioMode:(JLTranslateAudio *)mode;

/// Translation buffer
/// - Parameters:
///   - sourceType: source type
///   - cacheSize: remaining buffer size
-(void)translateNoteCacheInfo:(JLTranslateAudioSourceType)sourceType cacheSize:(uint32_t)cacheSize;

@end



typedef void(^JLTranslateGetModeInfoBlock)(JLTranslateSetMode *_Nullable mode,JL_CMDStatus status);

typedef void(^JLTranslateSetModeBlock)(JLTranslateSetResultType type,JL_CMDStatus status);

typedef void(^JLTranslateGetCacheInfoBlock)(JL_CMDStatus status,JLTranslateAudioSourceType sourceType,uint32_t cacheSize);

/// Translation interaction API
@interface JLTranslateSet : ECOneToMorePtl

@property(nonatomic, assign)NSTimeInterval cmdMaxTime;

/// Get the translation mode
/// - Parameters:
///   - manager: device object
///   - result: result callback
-(void)cmdGetModeInfo:(JL_ManagerM *)manager
               Result:(JLTranslateGetModeInfoBlock)result;

/// Set the translation mode
/// - Parameters:
///   - mode: mode
///   - manager: device
///   - result: result
-(void)cmdSetMode:(JLTranslateSetMode *)mode
          Manager:(JL_ManagerM *)manager
           Result:(JLTranslateSetModeBlock)result;


/// Get the available buffer of the device
/// - Parameters:
///   - manager: device
///   - type: source type
///   - result: result
-(void)cmdCheckCache:(JL_ManagerM *)manager SourceType:(JLTranslateAudioSourceType) type Result:(JLTranslateGetCacheInfoBlock)result;

/// Notify the translation mode
/// - Parameters:
///   - mode: mode
///   - manager: device
-(void)cmdNoteMode:(JLTranslateSetMode *)mode
           Manager:(JL_ManagerM *)manager;

/// Push translation audio
/// - Parameters:
///   - audio: audio
///   - manager: device
-(void)cmdPushAudioMode:(JLTranslateAudio *)audio
                Manager:(JL_ManagerM *)manager;


@end

NS_ASSUME_NONNULL_END
