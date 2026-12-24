//
//  JLTranslationManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2025/1/3.
//  Copyright © 2025 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JLTranslateAudio.h"
#import "JLModel_SPEEX.h"
#import "JLTranslateSetMode.h"
#import "JLTranslateSet.h"

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;

/// Translation callbacks
@protocol JLTranslationManagerDelegate <NSObject>

/// Initialization succeeded
/// @param uuid device UUID
-(void)onInitSuccess:(NSString *)uuid;

/// Mode changed
/// @param uuid device UUID
/// @param mode translation mode
-(void)onModeChange:(NSString *)uuid Mode:(JLTranslateSetMode *)mode;

/// Audio data
/// @param uuid device UUID
/// @param data audio data
-(void)onReceiveAudioData:(NSString *)uuid AudioData:(JLTranslateAudio *)data;

/// Error
/// @param uuid device UUID
/// @param err error
-(void)onError:(NSString *)uuid Error:(NSError *) err;

@optional

/// Call status
/// @param isCalling whether in a call
/// @param uuid device UUID
-(void)isOnCalling:(BOOL)isCalling UUID:(NSString *)uuid;

@end

typedef void(^JLTranslationManagerGetBlock)(JLTranslateSetMode *_Nullable mode,NSError *_Nullable err);

typedef void(^JLTranslationManagerSetBlock)(JLTranslateSetResultType status,NSError *_Nullable err);

/// Translation transfer management object
/// Translation transmission management object
@interface JLTranslationManager : NSObject

/// Delegate
@property (nonatomic, weak) id<JLTranslationManagerDelegate> delegate;

/// Maximum command timeout
/// Default is 10s
/// Command maximum timeout time
/// Default is 10s
@property (nonatomic, assign) NSTimeInterval cmdMaxTimeOut;

/// Maximum MTU, default is 200, at most no more than MTU - 20 byte
/// Max MTU, the default is 200, which is not greater than MTU - 20 byte
@property (nonatomic, assign) NSInteger maxMtu;

/// Device Bluetooth UUID
/// Device Bluetooth UUID
@property (nonatomic, strong, readonly) NSString *uuid;

/// Current translation mode
/// Current translation mode
@property (nonatomic, strong, readonly) JLTranslateSetMode *translateMode;

/// Recording strategy, default is recording on the phone
/// Recording policy, the default is to record on the phone
@property (nonatomic, assign) JLTranslateRecordType recordtype;

/// Whether in a call
/// Whether in a call
@property (nonatomic, assign) BOOL isCalling;

/// Device object
/// Device object
@property (nonatomic, strong, readonly) JL_ManagerM *manager;

/// Initialize
/// init
/// - Parameters:
///   - delegate: delegate JLTranslationManagerDelegate
///   - manager: device object DeviceManager
///   - result: callback
- (instancetype)initWithDelegate:(id<JLTranslationManagerDelegate>)delegate Manager:(JL_ManagerM *)manager Result:(void(^)(BOOL success, NSError *_Nullable err))result;

/// Whether the translation function is supported
/// Does it support translation function
- (BOOL)trIsSupportTranslate;

/// Whether to play through a2dp
/// Is it played through a2dp
- (BOOL)trIsPlayWithA2dp;


/// Whether it is working
/// Is it working
- (BOOL)trIsWorking;

/// Get the current translation mode
/// Get the current translation mode
/// The reply is returned through the JLTranslationManagerDelegate delegate callback
/// Reply content through JLTranslationManagerDelegate delegate
/// - Parameter block: callback
- (void)trGetCurrentTranslationMode:(JLTranslationManagerGetBlock _Nullable)block;

/// Start the translation mode
/// Start translation mode
/// - Parameter mode: translation mode
/// - Parameter block: callback
- (void)trStartTranslateMode:(JLTranslateSetMode *)mode Block:(JLTranslationManagerSetBlock _Nullable)block;

/// Exit the translation mode
/// Exit translation mode
/// - Parameter block: callback
- (void)trExitMode:(JLTranslationManagerSetBlock _Nullable)block;

/// Write translation audio; audio after translation/processing must be replied with the audio type of the original audio JLTranslateAudio
/// Write in translation audio, translation complete/operation complete audio need to carry the original audio JLTranslateAudio reply
/// - Parameters:
///   - audio: JLTranslateAudio type of the originally returned audio
///   - audioData: processed audio data
- (void)trWriteAudio:(JLTranslateAudio *)audio TranslateData:(NSData *)audioData;

/// Destroy
/// Destroy
/// If destroyed, a new object must be created, and the callbacks of this object will no longer work
/// Destroy, if it is destroyed, the callback of this object will be invalidated
- (void)trDestory;

@end

NS_ASSUME_NONNULL_END
