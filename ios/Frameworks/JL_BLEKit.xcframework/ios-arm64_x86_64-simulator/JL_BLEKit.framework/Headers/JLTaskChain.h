//
//  TaskChain.h
//  JL_BLEKit
//
//  Created by EzioChan on 2025/3/20.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
/*
 // Create a TaskChain instance
 JLTaskChain *chain = [[JLTaskChain alloc] init];

 // Add the first task: simulate a time-consuming operation that returns a result
 [chain addTask:^(id input, void (^completion)(id, NSError *)) {
     NSLog(@"Task 1 started");
     dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
         [NSThread sleepForTimeInterval:2];
         NSLog(@"Task 1 finished");
         completion(@"Result 1", nil);
     });
 }];

 // Add the second task: receive the result of task 1 and simulate an error
 [chain addTask:^(id input, void (^completion)(id, NSError *)) {
     NSLog(@"Task 2 received result: %@", input);
     dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
         [NSThread sleepForTimeInterval:2];
         NSLog(@"Task 2 hit an error");
         NSError *error = [NSError errorWithDomain:@"com.example.task" code:100 userInfo:@{NSLocalizedDescriptionKey:@"Task 2 failed"}];
         completion(nil, error);
     });
 }];

 // Add the third task: runs if the previous tasks succeed, otherwise it is not run
 [chain addTask:^(id input, void (^completion)(id, NSError *)) {
     NSLog(@"Task 3 received result: %@", input);
     dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
         [NSThread sleepForTimeInterval:2];
         NSLog(@"Task 3 finished");
         completion(@"Result 3", nil);
     });
 }];

 // Start the task chain and pass in the initial input
 [chain runWithInitialInput:nil completion:^(id result, NSError *error) {
     if (error) {
         NSLog(@"Task chain interrupted, error: %@", error.localizedDescription);
     } else {
         NSLog(@"Task chain fully finished, final result: %@", result);
     }
 }];
*/


/******************************************************************************************************************************
// Assume JLTaskChain and TaskOperation are already defined
// Simulate a task chain processing a list of strings
NSArray *taskList = @[@"Task A", @"Task B", @"Task C"];

 JLTaskChain *chain = [[JLTaskChain alloc] init];

// Iterate over the list and add a task for each element
for (NSString *taskName in taskList) {
    [chain addTask:^(id input, void (^completion)(id, NSError *)) {
        NSLog(@"Start processing: %@", taskName);
        // Simulate an asynchronous time-consuming operation
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [NSThread sleepForTimeInterval:1.0];
            // Simulation: if the task name is Task B, produce an error and do not run later tasks
            if ([taskName isEqualToString:@"Task B"]) {
                NSError *error = [NSError errorWithDomain:@"com.example.task" code:100 userInfo:@{NSLocalizedDescriptionKey:@"Task B failed"}];
                NSLog(@"Error while processing %@", taskName);
                completion(nil, error);
            } else {
                // Simulate normal processing and return the result
                NSString *result = [NSString stringWithFormat:@"%@ processed", taskName];
                NSLog(@"Processing complete: %@", result);
                completion(result, nil);
            }
        });
    }];
}

// Start the task chain; the initial input can be nil (or pass other data as needed)
[chain runWithInitialInput:nil completion:^(id result, NSError *error) {
    if (error) {
        NSLog(@"Task chain interrupted, error info: %@", error.localizedDescription);
    } else {
        NSLog(@"All tasks complete, final result: %@", result);
    }
}];
 */


@interface JLTaskChain : NSObject

// Array of task blocks, signature of each task block: ^(id input, void(^completion)(id output, NSError *error))
@property (nonatomic, strong) NSMutableArray *taskBlocks;
+ (void)cancelAllTasks;
- (void)addTask:(void (^)(id input, void (^completion)(id _Nullable output, NSError *_Nullable error)))task;
- (void)runWithInitialInput:(id _Nullable)input completion:(void (^)(id _Nullable result, NSError *_Nullable error))completion;
- (void)cancel;
@end

NS_ASSUME_NONNULL_END
