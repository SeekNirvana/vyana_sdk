//
//  ECBDTObjc.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/11/21.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ECBDTObjc : NSObject

@end

/// Reply data for device transfer parameters
@interface ECBDTBasic : NSObject
/// Operation type
/// 0: device transfer parameters
/// 1: transfer data
@property (nonatomic, assign) uint8_t op;

/// Mode
/// 0: read data
/// 1: send data
@property (nonatomic, assign) uint8_t way;

/// Data type
/// * 0: raw data
/// * 1: Alibaba Cloud data
/// * 2: RTC data
/// * 3: AI cloud
/// * 4: TTS speech synthesis
/// * 5: platform interface authentication information
/// * 6: esim card information
/// * 7: 4G module upgrade data
@property (nonatomic, assign) uint8_t type;

/// Version
@property (nonatomic, assign) uint8_t version;

/// Data
@property (nonatomic, copy)NSData *paramData;

-(instancetype)initData:(NSData *)data;

@end


// MARK: - Parsing of large data reply data (device reply)

/// Device transfer parameters (read reply)
@interface ECBDTReadResp : ECBDTBasic
/// Result code
@property (nonatomic, assign) uint8_t result;

/// Data length
@property (nonatomic, assign) uint32_t dtLen;

/// Total data CRC
@property (nonatomic, assign) uint16_t crc;

/// Negotiated send MTU value
@property (nonatomic, assign) uint16_t sendMtu;

/// Negotiated receive MTU value
@property (nonatomic, assign) uint16_t receiveMtu;

@end

/// Device transfer parameters (send reply)
@interface ECBDTWriteResp : ECBDTBasic
/// Result code
@property (nonatomic, assign) uint8_t result;

/// Negotiated send MTU value
@property (nonatomic, assign) uint16_t sendMtu;

/// Negotiated receive MTU value
@property (nonatomic, assign) uint16_t receiveMtu;

@end

// MARK: - Parsing of large data request data (device request)

/// Device transfer parameters (read request)
@interface ECBDTReadReq: ECBDTBasic

/// Negotiated send MTU value
@property (nonatomic, assign) uint16_t sendMtu;

/// Negotiated receive MTU value
@property (nonatomic, assign) uint16_t receiveMtu;

@end


/// Device transfer parameters (send request)
@interface ECBDTWriteReq : ECBDTBasic

/// Data length
@property (nonatomic, assign) uint32_t dtLen;

/// Total data CRC
@property (nonatomic, assign) uint16_t crc;

/// Negotiated send MTU value
@property (nonatomic, assign) uint16_t sendMtu;

/// Negotiated receive MTU value
@property (nonatomic, assign) uint16_t receiveMtu;

@end


// Transfer data command parameters
@interface ECBDTCmdData : NSObject<NSCopying>
/// Data type
/// * 0: raw data
/// * 1: Alibaba Cloud data
/// * 2: RTC data
/// * 3: AI cloud
/// * 4: TTS speech synthesis
/// * 5: platform interface authentication information
/// * 6: esim card information
/// * 7: 4G module upgrade data
@property (nonatomic, assign) uint8_t type;


/// Flag bit
/// YES: end
/// NO: continue
@property (nonatomic, assign) BOOL isEnd;

/// Sequence number
@property (nonatomic, assign) uint32_t seq;

/// crc
@property (nonatomic, assign) uint16_t crc;

/// Data offset
@property (nonatomic, assign) uint32_t offset;

/// Data length
@property (nonatomic, assign) uint16_t len;

/// Data
@property (nonatomic, copy)NSData *data;


-(instancetype)initData:(NSData *)data;

-(NSData *)beData;

/// Split packet data
/// - Parameters:
///   - mtu: the mtu for sending
///   - type: data type
///   - dt: file data
+(NSArray<ECBDTCmdData *>*)makeWithMtu:(uint16_t)mtu Type:(uint8_t) type Data:(NSData *)dt;

@end


NS_ASSUME_NONNULL_END
