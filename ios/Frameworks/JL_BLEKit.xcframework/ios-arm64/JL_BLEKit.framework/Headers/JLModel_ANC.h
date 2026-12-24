//
//  JLModel_ANC.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8,JL_AncMode) {
    JL_AncMode_Normal               = 0,    // Normal mode
    JL_AncMode_NoiseReduction       = 1,    // Noise reduction mode
    JL_AncMode_Transparent          = 2,    // Transparency mode
};

@interface JLModel_ANC : NSObject
@property(assign,nonatomic)JL_AncMode       mAncMode;               // Earphone noise reduction mode
@property(assign,nonatomic) uint16_t        mAncMax_L;              // Left ear maximum gain
@property(assign,nonatomic) uint16_t        mAncCurrent_L;          // Left ear current gain
@property(assign,nonatomic) uint16_t        mAncMax_R;              // Right ear maximum gain
@property(assign,nonatomic) uint16_t        mAncCurrent_R;          // Right ear current gain
-(NSData*)dataModel;
@end



/// Phone name / classic Bluetooth address information
@interface JLTWSAddrNameInfo : NSObject

/// Whether it is bound
@property(nonatomic,assign)uint8_t isBind;

/// Phone Bluetooth address
@property(nonatomic,strong)NSData *phoneEdrAddr;

/// Phone name
@property(nonatomic,strong)NSString *phoneName;

/// Initialize the data into an object
/// - Parameter data: data content
+(NSArray<JLTWSAddrNameInfo *>*)dataBeObjc:(NSData *)data;

@end
NS_ASSUME_NONNULL_END
