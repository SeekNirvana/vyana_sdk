//
//  JLOtaReConnectOption.h
//  JL_OTALib
//
//  Created by EzioChan on 2025/3/27.
//  Copyright © 2025 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLOtaReConnectOption : NSObject

/// Whether to use device authentication
@property (assign, nonatomic) BOOL deviceAuthorize;

/// Handshake (pairing) key
@property(strong,nonatomic)NSData *__nullable authKey;

/// Device service UUID
/// Default is AE00
@property (strong, nonatomic) NSString *serviceUUID;

/// Write characteristic UUID
/// Default is AE01
@property (strong, nonatomic) NSString *writeUUID;

/// Read characteristic UUID
/// Default is AE02
@property (strong, nonatomic) NSString *readUUID;

/// Whether to use the with-response mode
/// Default is NO
@property (assign, nonatomic) BOOL isWriteWithResponse;



+ (JLOtaReConnectOption *)defaultOption;

@end

NS_ASSUME_NONNULL_END
