//
//  JLModelCardInfo.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/11/30.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JLModel_File.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLCardInfo : NSObject

/// Storage type
/// 0x00 USB
/// 0x01 SD0
/// 0x02 SD1
/// 0x03 flash
/// 0x04 lineIn
/// 0x05 flash2
/// 0x06 flash3
/// 0x07 ReservedArea
@property(nonatomic,assign)uint8_t type;

/// Whether it is online
@property(nonatomic,assign)BOOL isOnline;

/// File handle
@property(nonatomic,copy)NSData *handle;

@end

/// Storage card information
@interface JLModelCardInfo:NSObject

/// Version information
@property(nonatomic,assign)uint8_t version;

/// Array of online storage cards
@property(nonatomic,strong,readonly)NSArray *cardArray;

/// USB online status
@property (nonatomic, assign) BOOL usbOnline;

/// SD0 online status
@property (nonatomic, assign) BOOL sd0Online;

/// SD1 online status
@property (nonatomic, assign) BOOL sd1Online;

/// lineIn online status
@property (nonatomic, assign) BOOL lineInOnline;

/// flash online status
@property (nonatomic, assign) BOOL flashOnline;

/// flash 2 online status
@property (nonatomic, assign) BOOL flash2Online;

/// flash 3 online status
@property (nonatomic, assign) BOOL flash3Online;

/// ReservedArea online status
@property (nonatomic, assign) BOOL reservedAreaOnline;

/// Whether the device is in a multiplexed state
@property (nonatomic, assign) BOOL isComplex;

/// USB handle
@property (nonatomic, copy)NSData *usbHandle;

/// SD0 handle
@property (nonatomic, copy)NSData *sd0Handle;

/// SD1 handle
@property (nonatomic, copy)NSData *sd1Handle;

/// flash handle
@property (nonatomic, copy)NSData *flashHandle;

/// flash2 handle
@property (nonatomic, copy)NSData *flash2Handle;

/// flash3 handle
@property (nonatomic, copy)NSData *flash3Handle;

/// ReservedArea handle
@property (nonatomic, copy)NSData *reservedAreaHandle;

/// Online card array information
@property (nonatomic, strong)NSArray <JLCardInfo *> *cardInfos;

-(instancetype)initData:(NSData *)data;

/// Whether any storage card is online
-(BOOL)hasStorageCard;

/// Get the storage card handle
/// - Parameter cardType: storage card type
-(NSData *_Nullable)getCardHandle:(JL_CardType)cardType;

@end




NS_ASSUME_NONNULL_END
