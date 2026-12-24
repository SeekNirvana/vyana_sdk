//
//  JLLogManager.h
//  JLLogHelper
//
//  Created by EzioChan on 2024/5/8.
//  Copyright © 2024 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Print macro
#define kJLLog(level,fmt...) [JLLogManager logLevel:level funcName:__FUNCTION__ line:__LINE__ format:fmt]

typedef NS_ENUM(NSInteger, JLLOG_LEVEL) {
    JLLOG_COMPLETE  = 0,
    JLLOG_DEBUG     = 1,
    JLLOG_INFO      = 2,
    JLLOG_WARN      = 3,
    JLLOG_ERROR     = 4,
};

/// Log printing
@interface JLLogManager : NSObject

/// Print the SDK version
+(void)sdkVersion;

/// Clear stored log output
+(void)clearLog;

/**
 *    Print text
 */
+(void)openLogTextFile;

/// Set the redirect path for saving the log file
/// @param path Path
+(void)redirectLogPath:(NSString *)path;

/// Log collection callback interface
/// @param block Callback
+(void)collectLog:(void(^)(NSString *log))block;

/// Print time
/// @param isTimeStamp Whether to print, default is false
+(void)logWithTimestamp:(BOOL)isTimeStamp;

/// Save and store the log
/// @param isSave Whether to save, default is yes
+(void)saveLogAsFile:(BOOL)isSave;

/// LOG enable and level; enabled at debug level by default.
/// @param enable LOG enable
/// @param isMore Whether to print [function name & line number]
/// @param level   LOG level
+(void)setLog:(BOOL)enable IsMore:(BOOL)isMore Level:(JLLOG_LEVEL)level;

/// Print function
/// @param level     LOG level
/// @param func       Function name
/// @param line       Line number
/// @param format   Content
+(void)logLevel:(JLLOG_LEVEL)level funcName:(const char* _Nullable)func line:(const int)line format:(NSString * _Nonnull)format,...;

/// Print
/// @param something Any string content
+(void)logSomething:(NSString *)something;

/// Print
/// @param level    LOG level
/// @param content   Content
+(void)logLevel:(JLLOG_LEVEL)level content:(NSString *)content;

/// Save log information to a file
/// @param logContent Log content
+(void)saveLog:(NSString *)logContent;

@end

NS_ASSUME_NONNULL_END
