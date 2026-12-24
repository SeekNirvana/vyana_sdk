//
//  ECBDTManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/11/20.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <JL_BLEKit/JL_BLEKit.h>

NS_ASSUME_NONNULL_BEGIN

@class JL_ManagerM;

@protocol ECBDTManagerProtocol <NSObject>

/// Large data transfer error
/// - Parameters:
///   - manager: device
///   - type: type
///   - error: error
-(void)ecBDTManagerError:(JL_ManagerM *)manager Type:(uint8_t) type  Error:(NSError *)error;

/// Received large data content pushed by the device / read by the SDK
/// - Parameters:
///   - manager: device
///   - type: type
///   - data: data block
///   - progress: progress
-(void)ecBDTManager:(JL_ManagerM *)manager Type:(uint8_t) type GetBigData:(NSData *)data Progress:(float) progress;

/// Finished receiving large data content pushed by the device / read by the SDK
/// - Parameters:
///   - manager: device
///   - type: type
///   - saveFilePath: where the data is stored
-(void)ecBDTManager:(JL_ManagerM *)manager Type:(uint8_t) type  FinishBigData:(NSString *)saveFilePath;


@optional

///  Progress of the data write actively initiated by the App
/// - Parameters:
///   - manager: device
///   - progress: data
///   - finish: whether it is complete
-(void)ecBDTManager:(JL_ManagerM *)manager SendBigDataPresent:(float )progress Finish:(BOOL)finish;

///  Device initiates a large data write operation
///  Data write to the App actively initiated by the device
/// - Parameters:
///   - manager: device
///   - type: type
///   - req: content requested to be written
-(void)ecBDTManager:(JL_ManagerM *)manager StartBigData:(ECBDTWriteReq *)req Type:(uint8_t) type;


/// Device initiates a large data read operation
/// Here the developer needs to reply to the content actively requested by the device
/// -(void)responseDev:(JL_ManagerM *)manager resp:(ECBDTReadReq *)req Data:(NSData *)data
/// - Parameters:
///   - manager: device
///   - type: type
///   - req: request content
-(void)ecBDTManager:(JL_ManagerM *)manager ReadBigData:(ECBDTReadReq *)req Type:(uint8_t) type;

/// Large data sending complete
/// - Parameter manager: device
/// - Parameter type: type
-(void)ecBDTManagerSendFinish:(JL_ManagerM *)manager  Type:(uint8_t) type;

@end

@interface ECBDTManager : ECOneToMorePtl

+(instancetype)share;

/// APP reads device data
/// - Parameters:
///   - manager: device
///   - type: data type
/// * 0: raw data
/// * 1: Alibaba Cloud data
/// * 2: RTC data
/// * 3: AI cloud
/// * 4: TTS speech synthesis
/// * 5: platform interface authentication information
/// * 6: esim card information
/// * 7: 4G module upgrade data
/// * 8: prompt tone file data
-(void)readData:(JL_ManagerM *)manager Type:(uint8_t)type;

/// APP writes device data
/// - Parameters:
///   - manager: device
///   - type: data type
/// * 0: raw data
/// * 1: Alibaba Cloud data
/// * 2: RTC data
/// * 3: AI cloud
/// * 4: TTS speech synthesis
/// * 5: platform interface authentication information
/// * 6: esim card information
/// * 7: 4G module upgrade data
/// * 8: prompt tone file data
///   - data: large data content
-(void)writeData:(JL_ManagerM *)manager Type:(uint8_t) type Data:(NSData*)data;

/// Respond to content the device actively reads
/// This method needs to be used together
/// -(void)ecBDTManager:(JL_ManagerM *)manager ReadBigData:(ECBDTReadReq *)req
/// - Parameters:
///   - manager: device
///   - req: the object requested by the device
///   - data: data content to be sent
-(void)responseDev:(JL_ManagerM *)manager resp:(ECBDTReadReq *)req Data:(NSData *)data;

@end

NS_ASSUME_NONNULL_END
