//
//  DFAction.h
//  DFUnits
//
//  Created by DFung on 16/1/25.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>



typedef void(^Action)(void);

@interface DFAction : NSObject

/**
 *  @how:Execution block on Asynchronous thread.
 */
+(void)subTask:(Action)block;

/**
 *  @how:Execution block on Synchronization thread.
 */
+(void)mainTask:(Action)block;

/**
 *  @how:Execution some blocks asynchronousily and make a summary.
 *  @tasks  block Array
 *  @block  final block
 */
+(void)subTasks:(NSArray*)tasks Final:(Action)block;

/**
 *  @how:Execution block after a few seconds.
 *  @param   sec     Delay time
 *  @param   block   Code block
 */
+(void)delay:(double)sec Task:(Action)block;

/**
 *  @how:Execution block only once.
 *  @param   block   Code block
 */
+(void)taskOnce:(Action)block;

/**
 *  @how:Execution block N times.
 *  @param   block   Code block
 *  @param   times   N
 */
+(void)task:(Action)block Times:(int)times;

/**
 *  Sets the minimum time interval (gap) for executing code.
 *  Returns YES: more than gap has passed; continuing is recommended.
 *  Returns NO: less than gap has passed; returning from the code is recommended.
 */
+(BOOL)setMinExecutionGap:(NSTimeInterval)gap;

/**
 *  @how: Timed processing.
 *  @return   NSTimer
 */
+(NSTimer*)timingStart:(SEL)sel target:(id)objc Time:(NSTimeInterval)sec;

/**
 *  @how: Pause timed processing.
 *  @return   NSTimer
 */
+(void)timingPause:(__weak NSTimer*)timer;
/**
 *  @how: Resume timed processing.
 *  @return   NSTimer
 */
+(void)timingContinue:(__weak NSTimer*)timer;
/**
 *  @how: Destroy the timed processing function.
 */
+(void)timingStop:(__weak NSTimer*)timer;

@end
