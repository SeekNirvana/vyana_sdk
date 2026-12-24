//
//  DFTime.h
//  
//
//  Created by Mac on 15/12/10.
//
//

#import <Foundation/Foundation.h>

@interface DFTime : NSObject
/**
 Returns a timestamp (unit: seconds)
*/
+(long)dateCurrent;

/**
 *  Get the iPhone time (as an array).
 *  @return @"2016" @"2" @"18" @"11" @"26" @"00"
 */
+(NSArray*)dateMembers;

/**
 *  Get the iPhone time (as a string).
 *  @return @"20160218112600"
 */
+ (NSString*)dateString;

/**
 *  Edit date and time
 */
+(NSDate*)makeDateYear:(int)y
                 Month:(int)mo
                   Day:(int)d
                  Hour:(int)h
                   Min:(int)m
                   Sec:(int)s;

/**
 *  Split a date string into time components, @"20160218112600" => @"2016" @"2" @"18" @"11" @"26" @"00"
 *  @param time     @"20160218112600"
 *  @return @"2016" @"2" @"18" @"11" @"26" @"00"
 */
+ (NSArray*)divideDateMembers:(NSString*)time;

/**
 *  Add a number of seconds to a time value.
 *  @param   sec     Number of seconds
 *  @param   date    @"20160218112600"
 */
+ (NSString*)addSec:(NSTimeInterval)sec OnDate:(NSString *)date;

/**
 *  Difference between two points in time. (timeA-timeB)
 *  @param   timeA    @"20160218112601"
 *  @param   timeB    @"20160218112600"
 */
+(NSTimeInterval)differenceOfDateA:(NSString*)timeA AndDateB:(NSString*)timeB;

/**
 *  Difference between two points in time. (dateA-dateB)
 *  @param   dateA
 *  @param   dateB
 */
+(NSTimeInterval)gapOfDateA:(NSDate*)dateA DateB:(NSDate*)dateB;


/**
 *  Current [day]
 */
+ (NSInteger)day:(NSDate *)date;

/**
 *  Current [month]
 */
+ (NSInteger)month:(NSDate *)date;

/**
 *  Current [year]
 */
+ (NSInteger)year:(NSDate *)date;

/**
 *  Current [weekday]
 */
+ (NSInteger)weekday:(NSDate *)date;

/**
 *  Which week of this month is this week?
 */
+ (NSInteger)firstWeekdayInThisMonth:(NSDate *)date;

/**
 *  Get the number of days in the current month
 */
+ (NSInteger)totaldaysInMonth:(NSDate *)date;

/**
 *  Time m months later/earlier.
 */
+ (NSDate *)changeMonth:(int)m onDate:(NSDate *)date;

/**
 *  Time d days later/earlier.
 */
+ (NSDate *)changeDay:(int)d onDate:(NSDate *)date;

/**
 *  Seconds conversion
 *  Input: 60 seconds      (uint32_t)
 *  Returns: 00:01:00 (NSString*)
 */
+(NSString*)stringFromSec:(uint32_t)sec;

@end
