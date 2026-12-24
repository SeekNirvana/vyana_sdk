//
//  JL_SpeexManager.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/12/17.
//  Modify By EzioChan on 2023/03/27.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>
#import <JL_BLEKit/JLModel_SPEEX.h>

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;
@class JL_SpeexManager;

/// Recording state delegate handling
@protocol JL_SpeexManagerDelegate <NSObject>
/// Recording data callback
/// - Parameters:
///   - manager: operating device
///   - data: data
-(void)speexManager:(JL_SpeexManager *)manager Audio:(NSData *)data;

/// Device side starts recording
/// - Parameters:
///   - manager: operating device
///   - param: recording parameters
-(void)speexManager:(JL_SpeexManager *) manager StartByDeviceWithParam:(JLRecordParams *)param;

/// Device side ends recording
/// - Parameters:
///   - manager: operating device
///   - param: voice assistant configuration parameters
-(void)speexManager:(JL_SpeexManager *) manager StopByDeviceWithParam:(JLSpeechRecognition *)param;

/// Recording state callback
/// - Parameters:
///   - manager: operating device
///   - status: status
-(void)speexManager:(JL_SpeexManager *)manager Status:(JL_SpeakType)status;

@optional
/// Recording state callback
/// - Parameters:
///   - manager: operating device
///   - status: recording status
///   - originator: side that initiated the status change
///   The params parameters are present only when the originator is Device; when recording ends, only the mVadWay property of params is usable
///   - params: recording parameters
-(void)speexManager:(JL_SpeexManager *)manager Status:(JL_SpeakType)status By:(JLCMDOriginator)originator With:(JLRecordParams *_Nullable) params __attribute__((deprecated("Use several other callbacks to implement callback methods")));
@end

/// Device recording management object
@interface JL_SpeexManager : NSObject

//MARK: - Sync Android Interface

@property(nonatomic,weak)id<JL_SpeexManagerDelegate> delegate;

-(instancetype)init __attribute__((unavailable("Use +shareSpeexManager:WithManager: instead.")));


/// Get the singleton
/// - Parameters:
///   - delegate: the delegate
///   - manager: operating device
+(JL_SpeexManager *)shareSpeexManager:(id<JL_SpeexManagerDelegate>) delegate WithManager:(JL_ManagerM *)manager;


/// Get the recording status
-(JL_SpeakType)cmdCheckRecordStatus;



/// Start recording
/// - Parameters:
///   - manager: operating device
///   - params: recording parameters
///   - result: command operation result callback
-(void)cmdStartRecord:(JL_ManagerM *)manager Params:(JLRecordParams *)params Result:(JL_CMD_RESPOND __nullable)result;


/// Stop recording
/// - Parameters:
///   - manager: operating device
///   - reason: VAD type
///   - result: command operation result callback
-(void)cmdStopRecord:(JL_ManagerM *)manager Reason:(JLSpeakDownReason) reason Result:(JL_CMD_RESPOND __nullable)result;

/// Stop recording 2
/// - Parameters:
///   - manager: operating device
///   - reason: vad type
///   - schr: voice settings assistant
///   - result: callback result
-(void)cmdStopRecord:(JL_ManagerM *)manager Reason:(JLSpeakDownReason)reason SpeechHelper:(JLSpeechRecognition *)schr Result:(JL_CMD_RESPOND __nullable)result;


/// Send a command to the speaker allowing it to start receiving voice; the speaker plays a prompt tone on receiving it
/// This command is used to agree to start recording when a recording initiated by the device is received.
/// That is, the reply handling after the delegate callback speexManagerStatus:(JL_SpeakType)status By:(JLCMDOriginator)originator With:(JLRecordParams *_Nullable) params is received
-(void)cmdAllowSpeak;


/// Refuse recording
/// Send a command to the speaker, not allowing voice to be received
/// This command is used to refuse to start recording when a recording initiated by the device is received.
/// That is, the reply handling after the delegate callback speexManagerStatus:(JL_SpeakType)status By:(JLCMDOriginator)originator With:(JLRecordParams *_Nullable) params is received
-(void)cmdRejectSpeak;

/** Stop voice
 Send a command to the speaker to stop receiving data, i.e. a sentence break is detected
 */
-(void)cmdSpeakingDone __attribute__((deprecated ( "This command is no longer valid, please use cmdStopRecord:(JL_ManagerM *)manager Reason:(JLSpeakDownReason) reason")));



@end

NS_ASSUME_NONNULL_END
