//
//  JL_SoundCardManager.h
//  JL_BLEKit
//
//  Created by Li Fang on 2021/12/20.
//  Modify by EzioChan on 2023/09/25.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>

NS_ASSUME_NONNULL_BEGIN


typedef NS_ENUM(uint8_t, JL_KalaoIndex) {
    /// Karaoke reverb
    JL_KalaoIndexReverberation  = 0,
    /// Karaoke delay
    JL_KalaoIndexDelayed        = 1,
    /// Karaoke volume
    JL_KalaoIndexVolume         = 2,
};

@class JL_ManagerM;

/// Sound card function
@interface JLSoundCardIndexValue : NSObject

@property (assign,nonatomic)uint8_t index;

@property (assign,nonatomic)uint16_t value;

@end

@protocol JLSoundCardMgrDelegate <NSObject>

/// Sound card control callback
/// - Parameters:
///   - mask: mask
///   - items: values corresponding to the mask
-(void)jlsoundCardMask:(uint64_t)mask values:(NSArray <JLSoundCardIndexValue *> *)items;

/// Sound card control callback
/// - Parameter frequencyArray: frequency array
-(void)jlsoundCardMicFrequency:(NSArray*)frequencyArray;

/// Sound card control callback
/// - Parameter eqArray: EQ array
-(void)jlsoundCardMicEQ:(NSArray*)eqArray;

@end


/// Karaoke (sound card control related)
@interface JL_SoundCardManager : NSObject

/// Karaoke component index
@property (assign,nonatomic)long index;

/// Karaoke component value
@property (assign,nonatomic)long value;

/// Karaoke mask returned by the firmware
@property (assign,nonatomic)uint64_t mask;

/// Sound card function parameter list
@property (strong,nonatomic)NSArray <JLSoundCardIndexValue *>* iVitems;

/// Karaoke frequency array
@property (strong,nonatomic)NSArray *micFrequencyArray;

/// Karaoke EQ array
@property (strong,nonatomic)NSArray *micEQArray;

/// Delegate
@property (weak,nonatomic)id<JLSoundCardMgrDelegate> delegate;

/// Set karaoke [index, value]
/// - Parameters:
///  - manager: device object
///  - index: index parameter type JL_KalaoIndex, currently supports setting reverb, delay and volume. (See the firmware json file for details)
///  - value:  0-100
///  - result: setting result
-(void)cmdSetKalaok:(JL_ManagerM *)manager Index:(JL_KalaoIndex)index Value:(uint16_t)value result:(JL_CMD_RESPOND)result;

/// Set karaoke [MIC EQ gain]
/// - Parameters:
///  - manager: device object
///  - array:  @[@(0),@(0),@(0),@(0),@(0)]  each value ranges over [-8.0 , +8.0].
///  - result: setting result
-(void)cmdSetKaraoke:(JL_ManagerM *)manager micEQ:(NSArray*)array result:(JL_CMD_RESPOND)result;

@end

NS_ASSUME_NONNULL_END
