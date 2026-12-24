//
//  JLDevPlayerCtrl.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/9/25.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/JL_BLEKit.h>

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;
@class JLDevPlayerCtrl;

/// Player callback
@protocol JLDevPlayerCtrlDelegate<NSObject>

/// Playing state
/// - Parameters:
///   - ctrl: player
///   - status: playback mode
-(void)jlDevPlayerCtrl:(JLDevPlayerCtrl *)ctrl playMode:(uint8_t)playMode;

/// Playback status callback
/// - Parameters:
///   - ctrl: player
///   - status: playback status
///   - card: the device currently playing
///   - time: current playback time
///   - total: total duration
-(void)jlDevPlayerCtrl:(JLDevPlayerCtrl *)ctrl playStatus:(uint8_t)status currentCard:(uint8_t)card currentTime:(uint32_t)time tolalTime:(uint32_t)total;

/// Play file callback
/// - Parameters:
///   - ctrl: player
///   - name: file name
///   - clus: file cluster number
-(void)jlDevPlayerCtrl:(JLDevPlayerCtrl *)ctrl fileName:(NSString *)name currentClus:(uint32_t)clus;

@end


/// Device player management class
@interface JLDevPlayerCtrl : JLCmdBasic

/// Playing state
@property(nonatomic,assign)uint8_t playStatus;

/// Device currently playing
/// 0x00 : USB
/// 0x01 : SD_0
/// 0x02 : SD_1
/// 0x03 : FLASH
/// 0x04 : LineIn
/// 0x05 : FLASH2
@property(nonatomic,assign)uint8_t currentCard;

/// Current playback time
@property(nonatomic,assign)uint32_t currentTime;

/// Total song duration
@property(nonatomic,assign)uint32_t tolalTime;

/// Name of the file currently playing
@property(nonatomic,strong)NSString *fileName;

/// Cluster number of the file currently playing
@property(nonatomic,assign)uint32_t currentClus;

/// Current playback mode
///  0x01: repeat all;
///  0x02: repeat device;
///  0x03: repeat one;
///  0x04: shuffle;
///  0x05: repeat folder
@property (nonatomic,assign)uint8_t playMode;

/// Delegate
@property(nonatomic,weak)id<JLDevPlayerCtrlDelegate> delegate;

/// Control the device player settings
/// - Parameters:
///   - cmd: operation command
///    0x01: PP button
///    0x02: previous track
///    0x03: next track
///    0x04: switch playback mode (current playback mode: cannot be specified, the device playback mode increments itself)
///    0x05: EQ
///    0x06: rewind
///    0x07: fast forward
///   - sec: time (needed for fast forward/rewind; 0 for other functions)
///   - manager: device object
///   - result: returned result
-(void)cmdPlayerCtrl:(uint8_t)cmd
              Second:(uint16_t)sec
             Manager:(JL_ManagerM *)manager
              Result:(JL_CMD_RESPOND __nullable)result;

@end

NS_ASSUME_NONNULL_END
