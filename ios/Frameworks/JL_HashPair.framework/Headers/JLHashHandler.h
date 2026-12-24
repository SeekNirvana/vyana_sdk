//
//  JLHashHandler.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/1/30.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^JLHashBlock)(BOOL ret);

@protocol JLHashHandlerDelegate <NSObject>

/// Data to send to the device for verification and authentication
/// - Parameter data: data
-(void)hashOnPairOutputData:(NSData*)data;

@end


/// Device authentication
@interface JLHashHandler : NSObject

@property(nonatomic,weak)id<JLHashHandlerDelegate> delegate;


/// APP side initiates device authentication
/// - Parameters:
///   - pKey: Encryption Key (empty by default)
///   - bk: Pairing authentication callback result
-(void)bluetoothPairingKey:(NSData *__nullable)pKey Result:(JLHashBlock)bk;


/// Reset the device authentication process
-(void)hashResetPair;


/// Fill in the device reply data
/// - Parameter rData: Data
-(void)inputPairData:(NSData*)rData;


/// Print the version of the current SDK
+(void)sdkVersion;

@end

NS_ASSUME_NONNULL_END
