//
//  JLModel_SPEEX.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Modify By EzioChan on 2023/03/27.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_SpeakType) {
    JL_SpeakTypeDo                  = 0,    // Start recording
    JL_SpeakTypeDone                = 1,    // End recording
    JL_SpeakTypeDoing               = 2,    // Recording
    JL_SpeakTypeDoneFail            = 0x0f, // Failed to end
};
typedef NS_ENUM(UInt8, JL_SpeakDataType) {
    JL_SpeakDataTypePCM             = 0,    // PCM data
    JL_SpeakDataTypeSPEEX           = 1,    // SPEEX data
    JL_SpeakDataTypeOPUS            = 2,    // OPUS data
    JL_SpeakDataTypeMSBC            = 3,    // MSBC data
    JL_SpeakDataTypeJLA_V2          = 4,    //JLA_V2
};

/// End reason
typedef NS_ENUM(UInt8, JLSpeakDownReason) {
    /// Normal
    JLSpeakDownNormal = 0x00,
    /// Cancel
    JLSpeakDownByDevice = 0x01
};

/// SampleRate
typedef NS_ENUM(UInt8, JLRecordSampleRate) {
    ///8000
    JLRecordSampleRate8K = 0x08,
    ///16000
    JLRecordSampleRate16K = 0x10
};






@interface JLModel_SPEEX : NSObject
@property(assign,nonatomic)JL_SpeakType     mSpeakType;
@property(assign,nonatomic)JL_SpeakDataType mDataType;
@property(assign,nonatomic)JLSpeakDownReason mDownReason;
@property(assign,nonatomic)uint8_t          mSampleRate;            // 0x08=8k, 0x10=16k
@property(assign,nonatomic)uint8_t          mVad;                   // Sentence segmentation side: 0: firmware 1: APP
@end


/// Voice assistant configuration parameters
@interface JLSpeechRecognition:NSObject

/// Whether to send the recognized text, 0: no 1: yes
@property(assign,nonatomic)BOOL sendText;

/// Whether to send the AI text, 0: no 1: yes
@property(assign,nonatomic)BOOL sendAIText;

/// Whether to play the AI TTS voice, 0: no 1: yes
@property(assign,nonatomic)BOOL needPlayTTS;

+(JLSpeechRecognition *)beObjc:(NSData *)data;

-(NSData *)beData;

@end


/// Recording parameter object
@interface JLRecordParams : NSObject

/// Audio type
@property(nonatomic,assign)JL_SpeakDataType mDataType;

/// VAD method
@property(assign,nonatomic)JLSpeakDownReason mVadWay;

/// Sample rate
@property(assign,nonatomic)JLRecordSampleRate mSampleRate;

/// Voice assistant configuration parameters
@property(strong,nonatomic)JLSpeechRecognition *speechRecognit;

@end


/// speech voice: AI cloud data format
@interface JLSpeechAiCloud : NSObject

/// Version information
@property(nonatomic,assign)uint8_t version;

/// Text type
/// 0 : watch local text (speech recognition)
/// 1 : AI reply text
/// 2 : error message text
@property(nonatomic,assign)uint8_t type;

/// Vendor
/// 0 : JieLi
/// 1 : iFLYTEK
@property(nonatomic,assign)uint8_t vendorID;

/// Valid data length
@property(nonatomic,assign)uint16_t lenght;

/// Data content
@property(nonatomic,strong)NSData *playload;

+(JLSpeechAiCloud *)beObject:(NSData *)data;

-(NSData *)beData;

@end

/// TTS speech synthesis data format
@interface JLSpeechTTSSynthesis : NSObject

/// Version information
@property(nonatomic,assign)uint8_t version;

/// Valid data length
@property(nonatomic,assign)uint16_t lenght;

/// Data content
@property(nonatomic,strong)NSData *playload;

-(NSData *)beData;

+(JLSpeechTTSSynthesis *)beObject:(NSData *)data;
@end

NS_ASSUME_NONNULL_END
