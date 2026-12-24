//
//  NfcModel.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/8/3.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


@interface NfcModel : NSObject

/// NFC tag
@property(nonatomic,assign)UInt16 idCard;

/// Reserved
@property(nonatomic,strong)NSData *reserver;

/// Device index
@property(nonatomic,strong)NSData *devHandler;

/// Update timestamp, used for sorting
@property(nonatomic,strong)NSDate *updateTime;

/// NFC data file name, in the format: XX.nfc, where XX is 0~9
@property(nonatomic,strong)NSString *nfcFileName;

/// Alias, maximum length 26 characters, pad the remainder with '\0'. Encoding: UTF-8 (reserved bits may decide this later). E.g.: office access card, home access card, etc.
@property(nonatomic,strong)NSString *nickName;

/// Variable field length, contains crc + nfc_id
@property(nonatomic,assign)UInt16 variableLength;

/// CRC of the NFC data
@property(nonatomic,strong)NSData   *crc;

/// Unique value of the nfc data
@property(nonatomic,strong)NSData   *nfc_id;


+(NfcModel *)initMsgModel:(NSData *)data;

/// Parse the NFC header data
/// @param basicData Raw data
+(NSArray<NfcModel *> *)initMSGModels:(NSData *)basicData;

@end

NS_ASSUME_NONNULL_END





@interface NfcFileModel : NfcModel

/// NFC data
@property(nonatomic,strong)NSData * _Nonnull nfcData;
@property(nonatomic,assign,readonly)UInt32  length;
+(NfcFileModel *_Nonnull)initFileModel:(NSData *_Nonnull)data;

@end




