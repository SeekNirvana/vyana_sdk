//
//  JL_SystemEQ.h
//  JL_BLEKit
//
//  Created by Li Fang on 2021/12/20.
//  Modify by EzioChan on 2023/09/22
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>


NS_ASSUME_NONNULL_BEGIN
@class JL_SystemEQ;
typedef void(^JLSystemEQResult)(JL_CMDStatus status,JL_SystemEQ * _Nullable model);

@interface JL_SystemEQ : JL_FunctionBaseManager

///  Current EQ mode
@property (assign,nonatomic) JL_EQMode eqMode;

/// EQ band count type
@property (assign,nonatomic) JL_EQType eqType;

/// EQ parameter value
/// (applies only when EQ Mode == CUSTOM)
@property (strong,  nonatomic) NSArray *eqArray;

/// Custom EQ array
@property (strong,  nonatomic) NSArray *eqCustomArray;

/// EQ frequencies
@property (strong,  nonatomic) NSArray *eqFrequencyArray;

/// Array of EQ preset values
@property (strong,nonatomic) NSArray <JLModel_EQ*> *eqDefaultArray;


/// Set the system EQ
/// - Parameters:
///   - eqMode: EQ mode
///   - params: EQ parameters
-(void)cmdSetSystemEQ:(JL_EQMode)eqMode Params:(NSArray* __nullable)params;

/// Query the system EQ content
-(void)cmdGetSystemEQ:(JLSystemEQResult)result;


@end

NS_ASSUME_NONNULL_END
