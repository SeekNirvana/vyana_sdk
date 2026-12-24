//
//  RTC_RingInfo.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Alarm ringtone information
@interface RTC_RingInfo : NSObject

/// Ringtone type
/// 0x00 Device default
/// 0x01 Selected from multimedia
@property (assign,nonatomic) uint8_t        type;

/// Device index
/// When type = 0, dev is reserved
/// When type = 1, dev is the selected device
@property (assign,nonatomic) uint8_t        dev;

/// Alarm file cluster number
/// When type = 0, clust is the index of the corresponding JLModel_Ring
/// When type = 1, clust is the cluster number of the selected alarm file
@property (assign,nonatomic) uint32_t       clust;

/// Ringtone name length
@property (assign,nonatomic) uint8_t        len;

/// Ringtone name
@property (strong,nonatomic) NSData         *data;

@end

NS_ASSUME_NONNULL_END
