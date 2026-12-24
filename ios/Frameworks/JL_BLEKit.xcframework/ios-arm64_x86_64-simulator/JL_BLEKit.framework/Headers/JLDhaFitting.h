//
//  JLDhaFitting.h
//  JL_BLEKit
//
//  Created by EzioChan on 2022/6/28.
//  Copyright © 2022 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN



@class JL_ManagerM;

/// Left/right channel type
typedef NS_ENUM(UInt8, DhaChannel) {
    /// Left channel
    DhaChannel_left = 0x00,
    /// Right channel
    DhaChannel_right = 0x01
};

/// Left/right ear fitting type
typedef NS_ENUM(UInt8, DhaFittingType) {
    /// Fit the left ear
    DhaFittingType_left = 0x00,
    /// Fit the right ear
    DhaFittingType_right = 0x00,
    /// Fit both ears
    DhaFittingType_All = 0x00,
};


/// Information of the hearing-assist earphone
@interface DhaFittingInfo : NSObject
/// /* Version number: DHA_FITTING_VERSION*/
@property(nonatomic,assign)uint8_t version;
/// /* Number of channels: DHA_FITTING_CHANNEL_MAX*/
@property(nonatomic,assign)uint8_t ch_num;
/// /* Channel frequency group: get the freq corresponding to the channel*/
@property(nonatomic,strong)NSArray *ch_freq;

- (instancetype)initWithData:(NSData *)basicData;

@end

@interface DhaFittingSwitch : NSObject

@property(nonatomic,assign)BOOL leftOn;

@property(nonatomic,assign)BOOL rightOn;

@end


/// Hearing-assist fitting object
@interface DhaFittingData : NSObject<NSCopying>
/// Left/right channel
@property(nonatomic,assign)DhaChannel channel;

/// Left switch
@property(nonatomic,assign)BOOL leftOn;
/// Right switch
@property(nonatomic,assign)BOOL rightOn;

/// Reserved
@property(nonatomic,assign)uint8_t reserved;
/// Channel frequency
@property(nonatomic,assign)uint16_t freq;
/// Channel gain
@property(nonatomic,assign)float gain;

-(NSData*)beData;

@end


typedef void(^DhaInfoBlock)(DhaFittingInfo *info,NSArray <NSNumber *>*gains);


@interface JLDhaFitting : NSObject

/// Get the basic hearing-assist information of the current device
/// @param result Hearing-assist earphone information
/// @param manager manager
+(void)auxiGetInfo:(DhaInfoBlock)result Manager:(JL_ManagerM*)manager;

/// Perform hearing-assist fitting
/// @param dhaFit Hearing-assist settings object
/// @param manager manager
/// @param result Device working status callback
-(void)auxiCheckByStep:(DhaFittingData *)dhaFit Manager:(JL_ManagerM*)manager Result:(JL_CMD_RESPOND __nullable)result;

/// Exit hearing-assist fitting
/// @param manager Command object
/// @param result Device working status callback
-(void)auxiCloseManager:(JL_ManagerM*)manager Result:(JL_CMD_RESPOND __nullable)result;

/// Save the fitting settings
/// @param gains Array of fitting gains
/// @param manager manager
/// @param type Left/right ear type
/// @param result Callback result
-(void)auxiSaveGainsList:(NSArray <DhaFittingData *>*) gains Manager:(JL_ManagerM*)manager  Type:(DhaFittingType)type Result:(JL_CMD_RESPOND __nullable)result;

@end

NS_ASSUME_NONNULL_END
