//
//  JLModel_Flash.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_FlashSystemType) {
    JL_FlashSystemType_FATFS        = 0,
    JL_FlashSystemType_RCSP         = 1,
};

@interface JLModel_Flash : NSObject

/// flash size
@property(assign,nonatomic)uint32_t         mFlashSize;

/// FAT system size
@property(assign,nonatomic)uint32_t         mFatfsSize;

/// System type 0: FATFS, 1: RCSP
@property(assign,nonatomic)JL_FlashSystemType mFlashType;

/// Current system status, 0x00 normal, 0x01 abnormal
@property(assign,nonatomic)uint8_t          mFlashStatus;

/// Flash version
@property(assign,nonatomic)uint16_t         mFlashVersion;

/// Read MTU
@property(assign,nonatomic)uint16_t         mFlashReadMtu;

/// Sector size
@property(assign,nonatomic)uint16_t         mFlashCluster;

/// Watch compatibility list "W001,W002,W003"
@property(strong,nonatomic)NSString         *mFlashMatchVersion;

/// Write MTU
@property(assign,nonatomic)uint16_t         mFlashWriteMtu;

/// Screen width
@property(assign,nonatomic)uint16_t         mScreenWidth;

/// Screen height
@property(assign,nonatomic)uint16_t         mScreenHeight;

+(JLModel_Flash*)modelWithFlash:(NSData *)flashData;

@end

NS_ASSUME_NONNULL_END
