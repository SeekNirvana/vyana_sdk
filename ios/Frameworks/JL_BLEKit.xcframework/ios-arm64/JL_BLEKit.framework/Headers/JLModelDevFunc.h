//
//  JLModelDevFunc.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/11/29.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLModelDevFunc : NSObject

/// Current mode
/// 0x16 means low power mode)
@property (nonatomic, assign) uint8_t currentModel;

/// Whether the device supports Bluetooth (EDR)
@property (nonatomic, assign) BOOL isSupportEDR;

/// Whether the device supports music mode
@property (nonatomic, assign) BOOL isSupportDevMusic;

/// Whether the device supports RTC
@property (nonatomic, assign) BOOL isSupportDevRTC;

/// Whether the device supports LineIn
@property (nonatomic, assign) BOOL isSupportDevLineIn;

/// Whether the device supports FM
@property (nonatomic, assign) BOOL isSupportDevFm;

/// Whether the device supports ambient light
@property (nonatomic, assign) BOOL isSupportDevLight;

/// Whether the device supports FMTX
@property (nonatomic, assign) BOOL isSupportDevFMTX;

/// Whether the device supports EQ
@property (nonatomic, assign) BOOL isSupportDevEQ;

/// Whether the device supports SPDIF
@property (nonatomic, assign, readonly) BOOL isSupportSPDIF;

/// Whether the device supports PC Server
@property (nonatomic, assign, readonly) BOOL isSupportPCServer;

/// Whether to show the usb, sd and linein functions that are offline
@property (nonatomic, assign) BOOL isShowOfflineFunc;

/// Whether the device has USB
@property (nonatomic, assign) BOOL isSupportUSB;

/// Whether the device has SD0
@property (nonatomic, assign) BOOL isSupportSD0;

/// Whether the device has SD1
@property (nonatomic, assign) BOOL isSupportSD1;

/// Whether the device supports internet radio
@property (nonatomic, assign) BOOL isSupportNetRadio;

-(instancetype)initWithData:(NSData *)data;

@end



NS_ASSUME_NONNULL_END
