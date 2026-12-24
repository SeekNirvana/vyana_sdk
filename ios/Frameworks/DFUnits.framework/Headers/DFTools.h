//
//  DFTools.h
//  DFUnits
//
//  Created by DFung on 16/1/22.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface DFTools : NSObject

/**
 *  NSString to NSMutableData
 *  
 *  @"ffff0000" => <ffff 0000>
 *
 *  @param str:NSString
 *  @return NSMutableData
 */
+(NSMutableData*)HexToData:(NSString*)hex;

/**
 *  NSData to NSString
 *
 *  <ffff 0000> => @"ffff0000"
 *
 *  @param data:NSData
 *  @return NSString
 */
+(NSString*)dataToHex:(NSData*)data;

/**
 *  Alignment data in length you like.
 *	Pad data to the specified length
 */
+(NSData*)alignment:(NSData*)data length:(NSInteger)len;

/**
 *  NSData ==> NSDictory.
 *	Converts Json bytes into an NSDictory.
 */
+(id)jsonWithData:(NSData*)data;

/**
 *  NSDictory ==> NSString.
 */
+(NSString*)dictionaryToJson:(NSDictionary *)dic;

/**
 *  NSDictory ==> NSData.
 */
+(NSData*)makeDataByDictionary:(NSDictionary *)dic;

/**
 *  NSData ==> NSDictory.
 */
+(NSDictionary*)makeDictionaryByData:(NSData *)data;

/**
 *  NSArray ==> NSString.
 */
+(NSString*)arrayToJson:(NSArray *)array;

/**
 *	Converts the 4 bytes of a uint32_t into NSData.
 */
+(NSData*)uInt32_data:(uint32_t)value;

/**
 *	Converts the 4 bytes of a uint32_t into NSData.
 *	@param endian: whether to change the byte order
 */
+(NSData*)uInt32_data:(uint32_t)value Endian:(BOOL)endian;

/**
 *	Converts the 2 bytes of a uint16_t into NSData.
 */
+(NSData*)uInt16_data:(uint16_t)value;

/**
 *	Converts the 2 bytes of a uint16_t into NSData.
 *	@param endian: whether to change the byte order
 */
+(NSData*)uInt16_data:(uint16_t)value Endian:(BOOL)endian;

+(NSData*)uInt8_data:(uint8_t)value;

/**
 *  Change Big Or Small Endian (changes the byte order of NSData.)
 *  <000f> => <0f00>
 *
 *  @param data:NSData
 *  @return NSData
 */
+(NSData*)changeBigOrSmall:(NSData*)data;

/**
 *  NSData to decimal
 *
 *  <000f> => 16
 *
 *  @param data:NSData
 *  @return NSInteger
 */
+(NSInteger)dataToInt:(NSData*)data;

/**
 *  Get the natural number: aByte ==> -1 0 1 2 3...
 */
+(int)getNaturalNumber:(NSData*)aByte;

/**
 *  Shorthand: [data subdataWithRange:NSMakeRange(index, length)];
 */
+(NSData*)data:(NSData*)data R:(NSInteger)index L:(NSInteger)length;

/**
 *  Shorthand: [[NSString alloc] initWithData:data encoding:encoding];
 */
+(NSString*)string:(NSData*)data Encode:(NSStringEncoding)encoding;

/**
 *  Shorthand: [NSString stringWithFormat:(NSString *)format, ...];
 */
+(NSString*)string:(NSArray*)array;


/**
 *  UNICODE encoded string
 */
+(NSString*)stringUnicode:(NSData*)data;

/**
 *  ANSI encoded string
 */
+(NSString*)stringANSI:(NSData*)data;

/**
 *  GBK encoded string
 */
+(NSString*)stringGBK:(NSData*)data;

/**
 *  Store to NSUserDefaults
 */
+(void)setUser:(id)objc forKey:(NSString*)key;

/**
 *  Read from NSUserDefaults
 */
+(id)getUserByKey:(NSString*)key;

/**
 *  Remove from NSUserDefaults
 */
+(void)removeUserByKey:(NSString*)key;


@end
