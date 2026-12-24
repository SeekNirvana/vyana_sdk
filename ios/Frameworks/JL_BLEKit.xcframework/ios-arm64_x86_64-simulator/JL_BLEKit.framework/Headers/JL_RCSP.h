//
//  JL_RCSP.h
//  JL_BLEKit
//
//  Created by zhihui liang on 2018/11/9.
//  Copyright © 2018 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_OpCode.h>

NS_ASSUME_NONNULL_BEGIN



@class JL_PKG;
@interface JL_RCSP : NSObject

/**
 Parse a JL data packet
 
 @param data convert the data into a JL_PKG model.
 @return JL_PKG data model
 */
+(JL_PKG*)rcspAnalysisData:(NSData*)data;

/**
 Generate an XM data packet
 
 @param pkg convert the JL_PKG model into data.
 @return data
 */
+(NSData*)rcspMakePackage:(JL_PKG*)pkg;

/**
 Analyze JL_PKG parameters
 
 @param pkg parse the xmData parameter part of JL_PKG into an array.
 @return parameter array
 */
+(NSArray*)rcspAnalysisParams:(JL_PKG*)pkg;

/**
 Decompose dJL_PKG information

 @param data information data in JL_PKG
 @return parameter c array
 */
+(NSArray*)rcspInfoArrFromData:(NSData*)data;

/// Split LTV data
/// This method is for an L length of 2Byte
/// @param data LTV data
+(NSArray*)rcspInfoFromData2ByteSize:(NSData*)data;

/**
 Generate JL_PKG parameters
 
 @param array convert the parameter array into data (note: array elements must be of type NSData).
 @return data
 */
+(NSData*)rcspMakeParams:(NSArray*)array;
@end

@interface JL_PKG : NSObject
@property(assign,nonatomic) uint16_t pkgIsCommand;       //1Bit
@property(assign,nonatomic) uint16_t pkgNeedResponse;    //1Bit
@property(assign,nonatomic) uint16_t pkgUnused;          //6Bits
@property(assign,nonatomic) uint16_t pkgOpCode;          //8Bits
@property(assign,nonatomic) uint16_t pkgLength;          // Parameter length (not counting itself)
@property(strong,nonatomic) NSData   *pkgData;           // Parameter data
@end
NS_ASSUME_NONNULL_END
