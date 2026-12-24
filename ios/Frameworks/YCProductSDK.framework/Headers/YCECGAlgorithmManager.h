//
//  YCECGAlgorithmManager.h
//  SmartHealthPro
//
//  Created by yc on 2020/11/25.
//  Copyright © 2020 yc. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NorchFilter.h"
#import "ECGAnaly.h"
#import "hrv_index.h"


NS_ASSUME_NONNULL_BEGIN

@interface YCECGAlgorithmManager : NSObject
 
/// Get the HRV value
@property (copy, nonatomic) void(^calculateHrvCallBack)(NSInteger hrvValue);

/// Get the RR interval and heart rate
@property (copy, nonatomic) void(^rriCache)(float rri, int heartRate);

/// Algorithm initialization
/// @param isEncryption Whether encrypted
- (void)initECGAlgorithmLibrary:(BOOL)isEncryption;

/// Receive the intermediate ECG data
- (CGFloat)receiveECGData:(CGFloat)data;


/// Get the final measurement result
- (void)getMeasurementResult:(short *)heartRate
                     qrsType:(int *)qrsType
                      afflag:(int *)afflag;



/// Get the body state, returns 0 for normal, other values are errors (deprecated)
/// @param rriDatas RR interval data
/// @param heavyLoad Load index
/// @param pressure Stress index
/// @param hrvNorm HRV index
/// @param body Body index
- (int)getBody:(NSArray *)rriDatas
      heavyLoad:(float *)heavyLoad
       pressure:(float *)pressure
        hrvNorm:(float *)hrvNorm
           body:(float *)body;

/// Get the ECG body-related parameters
/// @param heavyLoad Load index 0 ~ 100, five levels
/// @param pressure Stress index 0 ~ 100, four levels
/// @param hrvNorm HRV index 0 ~ 100, three levels
/// @param body Body index 0 ~ 100, three levels
/// @param sympatheticParasympathetic Sympathetic and parasympathetic nerve activity index, three levels
/// @param respiratoryRate Respiratory rate
- (void)getBody:(float *)heavyLoad
       pressure:(float *)pressure
        hrvNorm:(float *)hrvNorm
           body:(float *)body
sympatheticParasympathetic:(float *)sympatheticParasympathetic
respiratoryRate:(uint8_t *)respiratoryRate;


/// Convert ECG data
/// @param sourceData Raw ECG data
/// @param isOriginalData Whether it is marked as raw
/// @param gridSize Size of each grid cell
/// @param limitCount Number of grid cells on each of the upper and lower sides
+ (NSMutableArray *)converDrawData:(NSArray *)sourceData isOriginalData:(BOOL *)isOriginalData
              gridSize:(CGFloat) gridSize
            limitCount:(NSInteger)limitCount;

/// Convert the raw data to the data required by Kangyuan
/// @param sourceData Raw ECG data
+ (NSMutableArray *)converKanYanData:(NSArray *)sourceData;

/// Convert the plotting data
/// @param sroceData <#sroceData description#>
/// @param gridSize Size of each grid cell
/// @param limitCount Multiple of the upper and lower limit values
+ (NSMutableArray *)converECGDrawLineData:(NSArray *)sroceData gridSize:(CGFloat)gridSize limitCount:(NSInteger)limitCount ecgModel:(int)ecgModel ;

@end

NS_ASSUME_NONNULL_END
