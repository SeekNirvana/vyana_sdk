//
//  JL_NFC.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/8/2.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JL_TypeEnum.h"
#import "JL_ManagerM.h"

@class JL_RCSP;
@class JL_EntityM;
@class NfcFileModel;
@class NfcModel;
NS_ASSUME_NONNULL_BEGIN

typedef void(^NfcSyncResult)(UInt8 result,NSArray<NfcModel *> * _Nullable models);

typedef void(^NfcIDResult)(UInt16 result);

typedef void(^NfcDefaultResult)(BOOL result);

typedef void(^NfcBeginAddResult)(JL_EntityM *entity);


@interface JL_NFC : NSObject

-(instancetype)initWith:(JL_EntityM *)entity FileHandler:(JL_FileHandleType)handler;


/// Start syncing NFC information
-(void)w_syncNfcStart:(NfcSyncResult)result;


/// Modify NFC information
/// @param dict content to modify
/**
 Content of dict
 {
 @"timestamp" : NSDate()
 @"nickname" : @"My home"
 }
 If a key has no corresponding value, that item is not modified
 */
-(void)w_modifyNfc:(NSDictionary *)dict WithID:(UInt16)nfcID;


/// Delete NFC information
/// @param model nfc header model
-(void)w_deleteNfc:(NfcModel *)model;


/// Get the ID of the default NFC card currently in use
/// @param result NFC card id
-(void)w_getNfcDefaultCard:(NfcIDResult)result;


/// Set the default NFC information
/// @param model NFC header model
-(void)w_setNfcDefalutCard:(NfcModel *)model result:(NfcDefaultResult)result;


/// Notify that the default NFC changed
/// @param model NFC information header
-(void)w_NfcDefaultNotify:(NfcModel *)model;

/// Add an NFC file
/// @param model NFC file model
/// @param result start the transfer operation
/** examp.
 NfcFileModel *fm = [[NfcFileModel alloc] init];
//    fm.idCard = ...
//    fm.nfcFileName = ...
 JL_NFC *mgr = [[JL_NFC alloc] init];
 [mgr w_NfcAddCard:fm BeginAdd:^(JL_EntityM * _Nonnull entity) {
    // Large file transfer starts
     [entity.mCmdManager cmdBigFileData:#path WithFileName:#fileName Result:^(JL_BigFileResult result, float progress) {
         if (result == JL_BigFileTransferEnd) {
             // Finish adding the NFC file
             [mgr w_NfcEndAdd:fm];
         }
         
     }];
 }];
 */
-(void)w_NfcAddCard:(NfcFileModel *)model BeginAdd:(NfcBeginAddResult)result;

/// Adding the NFC file finished
/// @param model NFC file model
-(void)w_NfcEndAdd:(NfcFileModel *)model;

@end

NS_ASSUME_NONNULL_END
