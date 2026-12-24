//
//  JL_FmManager.h
//  JL_BLEKit
//
//  Created by Li Fang on 2021/12/20.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>


typedef NS_ENUM(UInt8, JL_FCmdFM) {
    JL_FCmdFMPP                     = 0x01, // FM pause/play
    JL_FCmdFMPonitBefore            = 0x02, // Previous frequency
    JL_FCmdFMPonitNext              = 0x03, // Next frequency
    JL_FCmdFMChannelBefore          = 0x04, // Previous channel
    JL_FCmdFMChannelNext            = 0x05, // Next channel
    JL_FCmdFMSearch                 = 0x06, // Scan
    JL_FCmdFMChannelSelect          = 0x07, // Select channel
    JL_FCmdFMChannelDelete          = 0x08, // Delete channel
    JL_FCmdFMFrequencySelect        = 0x09, // Select frequency
    JL_FCmdFMFrequencyDelete        = 0x0a, // Delete frequency
};

typedef NS_ENUM(UInt8, JL_FMSearch) {
    JL_FMSearchALL                  = 0x00, // FM pause/play
    JL_FMSearchForward              = 0x01, // Search forward
    JL_FMSearchBackward             = 0x02, // Search backward
    JL_FMSearchStop                 = 0x03, // Stop scanning
};

NS_ASSUME_NONNULL_BEGIN

@interface JL_FmManager : JL_FunctionBaseManager

/// Fm status
@property (assign,nonatomic) JL_FMStatus        fmStatus;

/// Fm frequency band range
///76.5-108.0Mhz
///87.5-108.0Mhz
@property (assign,nonatomic) JL_FMMode          fmMode;

/// Current fm
@property (strong,nonatomic) JLModel_FM          *currentFm;

/// Fm list
@property (strong,nonatomic) NSArray            *fmArray;

#pragma mark ---> FM related operations
/**
 @param cmd FM function
 @param search FM search
 @param channel FM channel
 @param frequency FM frequency
 @param result returned result
 */
-(void)cmdFm:(JL_FCmdFM)cmd
      Saerch:(JL_FMSearch)search
     Channel:(uint8_t)channel
   Frequency:(uint16_t)frequency
      Result:(JL_CMD_RESPOND __nullable)result;

@end

NS_ASSUME_NONNULL_END

