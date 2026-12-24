//
//  JLAIDialManager.h
//  JL_BLEKit
//
//  Created by EzioChan on 2023/10/12.
//  Copyright © 2023 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_FileManager.h>
#import <JL_BLEKit/JLAiManager.h>

NS_ASSUME_NONNULL_BEGIN
@class JL_ManagerM;
@class JLAIDialManager;

@protocol JLAIDialManagerDelegate <NSObject>

/// Device notifies the App of AI watch face screen changes
/// - Parameters:
///   - manager: ai dial manager
///   - status:0x00: exit the AI watch face function  0x01: enter the AI watch face function
-(void)aiDialManager:(JLAIDialManager *)manager didAiDialStatusChange:(uint8_t)status;

/// Start AI watch face generation
/// - Parameter manager: ai dial manager
-(void)aiDialdidStartCreateManager:(JLAIDialManager *)manager;

/// Record again
/// - Parameter manager: ai dial manager
-(void)aiDialdidRestartRecordManager:(JLAIDialManager *)manager;

/// AI watch face installation starts
/// - Parameter manager: ai dial manager
-(void)aiDialdidStartInstallManager:(JLAIDialManager *)manager;


/// Regenerate the watch face
/// - Parameter manager: ai dial manager
-(void)aiDialdidReCreateManager:(JLAIDialManager *)manager;

@end



/// ai dial manager
@interface JLAIDialManager : NSObject

/// Enter/exit AI watch face
@property (nonatomic, assign) BOOL isCreateing;

/// Thumbnail size, default 200*200
/// scale zoom size default 200*200
@property (nonatomic, strong) JLDialSize *scaleZoomSize;


/// Delegate
@property (nonatomic, weak) id<JLAIDialManagerDelegate> delegate;


/// AI watch face style display setting
/// - Parameter manager: device object
/// - Parameter style: style type
/// - Parameter result: callback object
-(void)aiDialSetManager:(JL_ManagerM *)manager AiStyle:(NSString *)style Result:(JL_CMD_RESPOND)result;


/// AI watch face tells the device that the thumbnail has been sent
/// - Parameter manager: device object
/// - Parameter path: target thumbnail path (location on the device) default "/VIE_THUMB"
/// - Parameter result: callback object
-(void)aiDialSendThumbAiImageTo:(JL_ManagerM *)manager withPath:(NSString *)path Result:(JL_CMD_RESPOND)result;

@end

NS_ASSUME_NONNULL_END
