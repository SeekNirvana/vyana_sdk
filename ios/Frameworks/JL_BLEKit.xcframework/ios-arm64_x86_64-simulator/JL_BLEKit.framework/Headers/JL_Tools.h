//
//  JL_Tools.h
//  JL_BLEKit
//
//  Created by zhihui liang on 2018/11/9.
//  Copyright © 2018 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/NSObject+JLTools.h>
#import <JLLogHelper/JLLogHelper.h>

NS_ASSUME_NONNULL_BEGIN
typedef void(^JL_Action)(void);
typedef void(^JL_Timer_BK)(void);

@class JL_Timer;
@interface JL_Tools : NSObject


/**
 Custom Data slicing.
 
 @param data data
 @param index offset
 @param length length
 @return the sliced data
 */
+(NSData*)data:(NSData*)data R:(NSInteger)index L:(NSInteger)length;
+(NSDictionary*)dictionaryData:(NSData*)data R:(NSInteger)index L:(NSInteger)length;

/**
 Convert NSData to decimal
 
 @param data data type
 @return NSInteger type
 */
+(NSInteger)dataToInt:(NSData*)data;

/**
 Convert NSData to NSString
 
 @param data data
 @return string
 */
+(NSString*)dataChangeToString:(NSData*)data;

/**
 Convert uint8_t to NSData
 
 @param value uint8_t type
 @return NSData
 */
+(NSData*)uInt8_data:(uint8_t)value;

/**
 Convert uint16_t to NSData
 
 @param value uint16_t type
 @param endian YES: little-endian  NO: big-endian
 @return NSData
 */
+(NSData*)uInt16_data:(uint16_t)value Endian:(BOOL)endian;

/**
 Convert uint32_t to NSData
 
 @param value uint32_t type
 @param endian YES: little-endian  NO: big-endian
 @return NSData
 */
+(NSData*)uInt32_data:(uint32_t)value Endian:(BOOL)endian;

/**
 Convert uint64_t to NSData
 
 @param value uint64_t type
 @param endian YES: little-endian  NO: big-endian
 @return NSData
 */
+(NSData*)uInt64_data:(uint64_t)value Endian:(BOOL)endian;

/**
 Convert int64_t to NSData
 
 @param value int64_t type
 @param endian YES: little-endian  NO: big-endian
 @return NSData
 */
+(NSData*)int64_data:(int64_t)value Endian:(BOOL)endian;

/**
 Endianness conversion

 @param data data
 @return the converted data
 */
+(NSData*)changeBigOrSmall:(NSData*)data;

/**
 Convert @"ffff0000" to <ffff 0000>, turning a hexadecimal string into NSData.
 
 @param hex such as @"ffff0000"
 @return NSData type => <ffff 0000>
 */
+(NSMutableData*)HexToData:(NSString*)hex;
/**
 *  Remove the terminator
 */
+(NSData*)cleanEOF:(NSData*)data;
/**
 Get the natural number: aByte ==> -2 -1 0 1 2 3...
 @param aByte data
 @return natural number
 */
+(int)getNaturalNumber:(NSData*)aByte;
+(int)getNaturalNumber_u16:(NSData*)u16Bytes;
+(int)getNaturalNumber_u32:(NSData*)u32Bytes;

/**
 Post a notification event
 
 @param name notification name
 @param object object passed
 */
+(void)post:(NSString*)name Object:(id __nullable)object;

/**
 Post a notification event
 
 @param name notification name
 @param object object passed
 @param info     information passed
 */
+(void)post:(NSString*)name Object:(id __nullable)object UserInfo:(NSDictionary* __nullable)info;
/**
 Listen for a notification event
 
 @param name notification name
 @param action method implementing it
 @param own listener
 */
+(void)add:(NSString*__nullable)name Action:(SEL)action Own:(id)own;

/**
 Stop listening for the notification
 
 @param name notification name
 @param own listener
 */
+(void)remove:(NSString*__nullable)name Own:(id)own;

/**
 Store an object in NSUserDefault (note: not applicable to mutable objects).
 
 @param objc object
 @param key key
 */
+(void)setUser:(id)objc forKey:(NSString*)key;

/**
 Get an object from NSUserDefault (note: not applicable to mutable objects).
 
 @param key key
 @return the object
 */
+(id _Nullable)getUserByKey:(NSString*)key;

/**
 Remove the corresponding object from NSUserDefault
 
 @param key key
 */
+(void)removeUserByKey:(NSString*)key;


/**
 Execute a block after a delay.
 
 @param sec delay time (seconds)
 @param block code block
 */
+(void)delay:(double)sec Task:(JL_Action)block;

/**
 Execute a block asynchronously.
 
 @param block code block
 */
+(void)subTask:(JL_Action)block;

/**
 Execute a block on the main thread.
 
 @param block code block
 */
+(void)mainTask:(JL_Action)block;


/**
 Create a new timer
 
 @param sel method to execute
 @param objc target object
 @param sec interval (seconds)
 @return NSTimer
 */
+(NSTimer*)timingStart:(SEL)sel target:(id)objc Time:(NSTimeInterval)sec;


/**
 Pause the timer
 
 @param timer Timer pointer
 */
+(void)timingPause:(__weak NSTimer*)timer;

/**
 Resume the timer
 
 @param timer Timer pointer
 */
+(void)timingContinue:(__weak NSTimer*)timer;


/**
 Destroy the timer
 
 @param timer Timer pointer
 */
+(void)timingStop:(__weak NSTimer*)timer;


/**
 Create a new file at an existing file path.
 
 @param sPath Sandbox
 @param mPath Intermediate path
 @param file File name
 @return The completed path
 */
+(NSString*)createOn:(NSSearchPathDirectory)sPath
          MiddlePath:(NSString*)mPath
                File:(NSString*)file;

/**
 List the file path
 
 @param sPath Sandbox
 @param mPath Intermediate path
 @param file File name
 @return Full path
 */
+(NSString*)listPath:(NSSearchPathDirectory)sPath
          MiddlePath:(NSString*)mPath
                File:(NSString*)file;

/**
 *  Purpose: [find] a file under the path you want.
 *  @param   sPath     System path
 *  @param   mPath     Intermediate path    -->> @"test1/test2/test3" <<--
 *  @param   file      File name
 */
+(NSString*)findPath:(NSSearchPathDirectory)sPath
          MiddlePath:(NSString*)mPath
                File:(NSString*)file;

/**
 *  Purpose: find a file in the Project resources.
 * (First add the resource file to Copy Bundle Resources in the project.)
 *  @param   file      File name
 *  @return The path of the file.
 */
+(NSString*)find:(NSString *)file;

/**
 *  Whether a given path exists.
 *  @param   path   File path
 *  @return  YES or NO.
 */
+(BOOL)isExistsPath:(NSString*)path;
/**
 Delete a file
 @param path Full path
 @return Success or failure
 */
+(BOOL)removePath:(NSString*)path;

/**
 *  Purpose: file items in a folder.
 *  @param   path      Folder path
 */
+(NSArray*)subPaths:(NSString*)path;

/**
 *  Purpose: parse a JSON file.
 *  @param   path      File path
 */
+(id)JsonPath:(NSString*)path;

/**
 *  NSArray ==> NSString.
 */
+(NSString*)arrayToJson:(NSArray *)array;

/**
 Overwrite the file with data
 
 @param data data
 @param path File path
 @return Success or failure
 */
+(BOOL)writeData:(NSData*)data fillFile:(NSString*)path;

/**
 Write data to the end of the file
 
 @param data data
 @param path File path
 */
+(void)writeData:(NSData*)data endFile:(NSString*)path;

/**
 Write data at an offset position in the file
 
 @param data data
 @param seek Offset
 @param path File path
 */
+(void)writeData:(NSData*)data Seek:(unsigned long long)seek File:(NSString*)path;

/**
 *  UNICODE encoded string (little-endian)
 */
+(NSString*)stringUnicode:(NSData*)data;

/**
 *  UNICODE encoded string (big-endian)
 */
+(NSString*)stringUnicodeBig:(NSData*)data;

/**
 *  ANSI encoded string
 */
+(NSString*)stringANSI:(NSData*)data;

/**
 *  GBK encoded string
 */
+(NSString*)stringGBK:(NSData*)data;

/**
 *  Large file transfer, long and short file names (remove unnecessary characters)
 */
+(NSData*)stringBigFileWithNeedRemoveUnnecessaryPunctuationCharactersWithString:(NSString*)name withFileNameIndex:(int)fileNameIndex;


/// Large file transfer file name setting
/// Unicode encoding
/// - Parameters:
///   - name: file name
///   - fileNameIndex: index
///   - encodeType: Encoding format
+(NSData *)stringBigFileUnicode:(NSString *)name withFileNameIndex:(int)fileNameIndex WithEncode:(NSStringEncoding) encodeType;
/**
 * Remove unnecessary characters  \ / : " < > . 
 */
+(NSString *)removeUnnecessaryPunctuationCharactersWithString:(NSString *)textString;

/**
 * Remove target characters from the name
 * @param pattern Target characters to remove
 * NSString *pattern = @"[/:*?\"<>|]";
 * @param textString Source string
 */
+(NSString *)removeCharacters:(NSString*)pattern WithString:(NSString *)textString;

/**
 *  Large file transfer, long and short file names
 */
+(NSData*)stringBigFile:(NSString*)name withFileNameIndex:(int)fileNameIndex;

/**
 *  Strip special characters
 */
+(NSString*)removeSpecialStrings:(NSString*)name;
/**
 *  Returns a timestamp (unit: seconds)
 */
+(long)dateCurrent;


/// Convert data to LTV format
/// @param type type
/// @param data data
+(NSData *)beLtv:(uint8_t)type Data:(NSData*)data;



@end

@interface JL_Timer : NSObject
@property(nonatomic,assign)NSInteger            subTimeout; // Timeout (default 5s)
@property(nonatomic,assign)NSTimeInterval       subScale;   // Default 1.0s
-(void)waitForTimeoutResult:(JL_Timer_BK)result;
-(void)continueTimeout;
-(void)cancelTimeout;
-(void)threadWait;
-(void)threadContinue;
@end

NS_ASSUME_NONNULL_END
