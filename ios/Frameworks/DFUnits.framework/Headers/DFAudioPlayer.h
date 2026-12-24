//
//  DFAudioPlayer.h
//  AiRuiSheng
//
//  Created by DFung on 2017/2/22.
//  Copyright © 2017 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import "MusicOfPhoneMode.h"
#import "DFNetPlayer.h"

#pragma mark --> [State] callback
#define kDFAudioPlayer_PLAY             @"DF_PLAY"
#define kDFAudioPlayer_CONTINUE         @"DF_CONTINUE"
#define kDFAudioPlayer_PAUSE            @"DF_PAUSE"
#define kDFAudioPlayer_FINISH           @"DF_FINISH"
#define kDFAudioPlayer_ERROR            @"DF_ERROR"
#define kDFAudioPlayer_UPDATE           @"DF_UPDATE"
/**
 *  note object @param NSString --> @"PLAY" @"FINISH" @"ERROR"
 */
#define kDFAudioPlayer_NOTE             @"DF_AU_NOTE"

#pragma mark --> [Volume] callback
#define kDFAudioPlayer_VOLUME_CHANGE    @"DF_AU_VOLUME_CHANGE"

#pragma mark --> [Progress] callback
/**
 *  note object @param NSDictionary --> @{@"TIME_NOW":current time,
 *                                        @"TIME_END":end time,
 *                                        @"PROGRESS":playback progress}
 */
#define kDFAudioPlayer_PROGRESS         @"DF_AU_PROGRESS"

#pragma mark --> [Network loading speed] callback
#define kDFAudioPlayer_NET_SPEED        @"DF_AU_NET_SPEED"

#pragma mark --> [Network loading time difference] callback
#define kDFAudioPlayer_NET_TIMEGAP      @"DF_AU_NET_TIMEGAP"

#pragma mark --> [Music interrupted by the system] callback
#define kDFAudioPlayer_PLAYER_INTERRUPTION          @"DFAudioPlayer_PLAYER_INTERRUPTION"
#define kDFAudioPlayer_PLAYER_INTERRUPTION_END      @"DFAudioPlayer_PLAYER_INTERRUPTION_END"
#define kDFAudioPlayer_PLAYER_INTERRUPTION_END_FLAG @"DFAudioPlayer_PLAYER_INTERRUPTION_END_FLAG"

typedef enum : NSUInteger {
    DFAudioPlayer_ALL_LOOP,
    DFAudioPlayer_ONE_LOOP,
    DFAudioPlayer_RANDOM,
    DFAudioPlayer_ROUND
} DFAudioPlayer_MODE;

typedef enum : NSUInteger {
    DFAudioPlayer_STOP,
    DFAudioPlayer_PLAYING,
    DFAudioPlayer_PAUSE,
    DFAudioPlayer_PENDING,
} DFAudioPlayer_STATE;

typedef enum : NSUInteger {
    DFAudioPlayer_TYPE_IPOD  = 0,
    DFAudioPlayer_TYPE_PATHS = 1,
    DFAudioPlayer_TYPE_NET   = 2,
    DFAudioPlayer_TYPE_NONE
} DFAudioPlayer_TYPE;

@interface DFAudioPlayer : NSObject

@property(nonatomic,strong) AVAudioPlayer        *mPlayer;
@property(nonatomic,strong) DFNetPlayer          *mNetPlayer;
@property(nonatomic,strong) NSMutableArray       *mList; //MusicOfPhoneMode
@property(nonatomic,weak  ) MusicOfPhoneMode     *mNowItem;
@property(nonatomic,assign) DFAudioPlayer_MODE   mMode;
@property(nonatomic,assign) DFAudioPlayer_STATE  mState;
@property(nonatomic,assign) DFAudioPlayer_TYPE   mType;
@property(nonatomic,assign) NSInteger            play_index;


#pragma mark - Type of the current player
/**
 *  @used Type of the current player.
 */
+(DFAudioPlayer_TYPE)currentType;

#pragma mark - Player currently in use
/**
 *  @used Type of the current player.
 */
+(DFAudioPlayer*)currentPlayer;

#pragma mark - Restore song information state
+(void)recoveryMusicInfo;

#pragma mark - ipod (instance_0)
/**
 *  @used iPod music player.
 */
+(id)sharedMe;

/**
 *  @used Reload iPod songs.
 */
-(void)reloadPhoneMusic;

/**
 *  @used Filter ipod songs.
 */
+(NSArray*)filterMusic:(NSString*)name;

#pragma mark - Music file (instance_1)
/**
 *  @used File music player.
 */
+(id)sharedMe_1;

/**
 *  @used File music player, passing in the song path.
 */
+(id)sharedMeByPaths:(NSArray*)paths;

/**
 *  @used Reset the passed-in song path.
 */
-(void)resetPaths:(NSArray*)paths;


#pragma mark - Network audio (instance_2)
/**
 *  @used Network music player.
 */
+(id)sharedMe_2;

/**
 *  @used Mode for importing a network url.
 */
-(void)setNetPaths:(NSArray*)paths;

#pragma mark - Operation methods
/**
 *  @used Set the phone volume.
 *  @param  volume (volume)
 */
-(void)setPhoneVolume:(float)volume;

/**
 *  @used Get the phone volume.
 *  @param  volume (volume)
 */
+(float)getPhoneVolume;

/**
 *  @used Get the player volume.
 *  @param  volume (volume)
 */
+(float)getPlayerVolume;

/**
 *  1. Find the following two methods in APPDelegate:
 *  @see - application:didFinishLaunchingWithOptions:
 *       Enter the code: [application beginReceivingRemoteControlEvents];
 *
 *  @see - applicationWillTerminate:
 *       Enter the code: [application endReceivingRemoteControlEvents];
 *  
 *  2. And implement the following method in APPDelegate:
 *       -(void)remoteControlReceivedWithEvent:(UIEvent*)event{
 *          if (event) {
 *              [DFAudioPlayer receiveRemoteEvent:event];
 *          }
 *       }
 *
 *  @used Responds to remote events, for functions such as changing songs from the lock screen.
 *  @param  event (event class)
 */
+(void)receiveRemoteEvent:(UIEvent*)event;


/**
 Get the time of the currently playing music

 @param path Music file path
 @return Time
 */
-(uint32_t)songTimePath:(NSString*)path;

/**
 *  @used Get the melody of the currently playing music.
 *  @return Melody data
 */
-(NSData*)didRhythmData;

/**
 *  @used Play the music with the given index.
 *  @param  index (index 0...N)
 */
-(void)didPlay:(NSInteger)index;

/**
 *  @used Resume music playback.
 */
-(void)didContinue;

/**
 *  @used Resume the previous player's music.
 */
+(void)didContinueLast;

/**
 *  @used Pause music.
 */
-(void)didPause;

/**
 *  @used Pause all music.
 */
+(void)didAllPause;

/**
 *  @used Pause playback of the previous player's music.
 */
+(void)didPauseLast;

/**
 *  @used The player's previous state.
 */
+(DFAudioPlayer_STATE)didLastState;

/**
 *  @used Stop music.
 */
-(void)didStop;

/**
 *  @used Next track.
 */
-(void)didNext;

/**
 *  @used Previous track.
 */
-(void)didBefore;

/**
 *  @used Start over.
 */
-(void)didRepeat;



@end
