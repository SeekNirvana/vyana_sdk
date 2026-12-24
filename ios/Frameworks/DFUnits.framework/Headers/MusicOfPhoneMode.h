//
//  MusicOfPhoneMode.h
//  AiRuiSheng
//
//  Created by DFung on 2017/2/22.
//  Copyright © 2017 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <MediaPlayer/MediaPlayer.h>

@interface MusicOfPhoneMode : NSObject

@property(nonatomic,assign) BOOL         isPlaying;
@property(nonatomic,assign) NSInteger    mIndex;
@property(nonatomic,strong) MPMediaItem  *mItem;
@property(nonatomic,strong) NSString     *mPath;
@property(nonatomic,strong) NSString     *mUrl;
@property(nonatomic,strong) NSString     *mImgUrl;
@property(nonatomic,strong) NSString     *mTitle;
@property(nonatomic,strong) NSString     *mArtist;
@property(nonatomic,strong) UIImage      *mImage;
@property(nonatomic,assign) uint32_t     mTime;
@property(nonatomic,strong) id           mMediaItem;

/**
 *  Purpose: get the song artwork at a custom size. (For songs in the iPod)
 *
 */
-(UIImage*)getImage:(CGSize)size;

@end
