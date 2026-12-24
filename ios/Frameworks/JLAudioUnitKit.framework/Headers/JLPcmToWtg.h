//
//  JLPcmToWtg.h
//  JLAudioUnitKit
//
//  Created by EzioChan on 2025/1/21.
//  Copyright © 2025 ZhuHai JieLi Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JLPcm2WtgModel : NSObject <NSCopying>

/// Audio file
@property (nonatomic, copy) NSString *pcmPath;

/// Output file
@property (nonatomic, copy) NSString *wtgPath;

@end


/// JLPcmToWtgProtocol
@protocol JLPcmToWtgDelegate <NSObject>

/// Audio transcoding complete
/// - Parameter model: audio transcoding model
- (void)convertPcmToWtgDone:(JLPcm2WtgModel *)model;

@end

/// Audio transcoding
/// PCM to WTG
@interface JLPcmToWtg : NSObject

- (instancetype)init NS_UNAVAILABLE;

/// Initialize audio transcoding
/// - Parameter delegate: audio transcoding delegate
- (instancetype)initWithDelegate:(id<JLPcmToWtgDelegate>)delegate;

/// Audio transcoding
/// The current interface model only limits the PCM file format to: 8k 16bit
/// Input pcm file (16bit, little-endian, 8k sample rate), wtg_filename: output wtg file
/// - Parameter model: audio transcoding model
-(void)convertPcmToWtg:(JLPcm2WtgModel *)model;

@end

NS_ASSUME_NONNULL_END
