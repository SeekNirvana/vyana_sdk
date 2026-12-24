//
//  JLModel_EQ.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_EQMode) {
    JL_EQModeNORMAL                 = 0,    // Natural
    JL_EQModeROCK                   = 1,    // Rock
    JL_EQModePOP                    = 2,    // Pop
    JL_EQModeCLASSIC                = 3,    // Classical
    JL_EQModeJAZZ                   = 4,    // Jazz
    JL_EQModeCOUNTRY                = 5,    // Country
    JL_EQModeCUSTOM                 = 6,    // User defined
    JL_EQModeLATIN                  = 7,    // Latin
    JL_EQModeDANCE                  = 8,    // Dance
};

@interface JLModel_EQ : NSObject
@property(assign,nonatomic)JL_EQMode        mMode;
@property(strong,nonatomic)NSArray *__nullable mEqArray;
@end

NS_ASSUME_NONNULL_END
