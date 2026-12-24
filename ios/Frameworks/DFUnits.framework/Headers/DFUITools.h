//
//  DFUITools.h
//  DFUnits
//
//  Created by DFung on 2016/12/9.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

typedef void (^TipsCompletion) (void);


@class DFTips;
@interface DFUITools : NSObject

#define kDF_SCR_W_0         (int)[DFUITools screen_W]
#define kDF_SCR_H_0         (int)[DFUITools screen_H]

#define kDF_SCR_W_1         (int)[DFUITools screen_1_W]
#define kDF_SCR_H_1         (int)[DFUITools screen_1_H]
#define kDF_RGBA(r,g,b,a)   [UIColor colorWithRed:((r)/255.0) green:((g)/255.0) blue:((b)/255.0) alpha:(a)]

#pragma mark Screen size
/**
 *  Device screen [width]
 */
+(CGFloat)screen_W;

/**
 *  Device screen [height]
 */
+(CGFloat)screen_H;

/**
 *  Device portrait [width]
 */
+(float)screen_1_W;

/**
 *  Device portrait [height]
 */
+(float)screen_1_H;

/**
 *  iPhone portrait [width]
 */
+(float)screen_2_W;

/**
 *  iPhone portrait [height]
 */
+(float)screen_2_H;

/**
 *  Get the phone version
 */
+(float)getVersion;

/**
 *  Get the current device UUID
 */
+(NSString*)getUUID;

/**
 *  Get the current UIWindow
 */
+(UIWindow*)getWindow;

/**
 *  Localization: current system language
 */
+(NSString*)systemLanguage;

/**
 *  Localization: select
 */
+(void)languageSet:(NSString*)lan;

/**
 *  Localization: translate
 */
+(NSString*)languageText:(NSString*)key Table:(NSString*)table;

/**
 *  Set the image of a UIButton
 */
+(void)setButton:(UIButton*)btn Image:(NSString*)image;
+(void)setButton:(UIButton*)btn Image_1:(UIImage*)image;

/**
 *  Set the text of a UIButton
 */
+(void)setButton:(UIButton*)btn Text:(NSString*)text;

/**
 *  Set the font color of a UIButton
 */
+(void)setButton:(UIButton*)btn Color:(UIColor*)color;

/**
 *  Get the [height] of a [fixed-width Label].
 */
+ (CGFloat)labelHeightByWidth:(CGFloat)width Text:(NSString *)text Font:(UIFont *)font;

/**
 *  Get the [width] of a [fixed-width Label].
 */
+ (CGFloat)labelWidthByWidth:(CGFloat)width Text:(NSString *)text Font:(UIFont *)font;

/**
 *  Load the UI from a Nib file.
 */
+(id)loadNib:(NSString*)name;


/**
 *  Add a touch event.
 */
+(UITapGestureRecognizer*)addSingleTaps:(int)taps
                                   View:(UIView*)view
                                 Target:(id)target
                                 Action:(SEL)action;


/**
 *  Create a UIColor from [RGB values] and [Alpha transparency]
 */
+(UIColor*)colorR:(float)r G:(float)g B:(float)b AP:(float)ap;




#pragma mark >>> DFTips___APIs___
+ (DFTips *)showHUDWithLabel:(NSString *)labelText
                      onView:(UIView *)view;

+ (DFTips *)showHUDWithLabel_1:(NSString *)labelText
                        onView:(UIView *)view;

+ (DFTips *)showHUDWithDetailLabel:(NSString *)detailLabelText
                            onView:(UIView *)view;

+ (DFTips *)showHUDOnWindowWithLabel:(NSString *)labelText;

+ (DFTips *)showHUDWithLabel:(NSString *)labelText
                      onView:(UIView *)view
                            color:(UIColor *)color;

+ (DFTips *)showHUDWithLabel:(NSString *)labelText
                      onView:(UIView *)view
                       color:(UIColor *)color
              labelTextColor:(UIColor *)textColor
      activityIndicatorColor:(UIColor *)actIndicatorColor;

+ (DFTips *)showHUDWithLabel:(NSString *)labelText
                onView:(UIView *)view
                 alpha:(float)alpha
                 color:(UIColor *)color
        labelTextColor:(UIColor *)textColor
      activityIndicatorColor:(UIColor *)actIndicatorColor;

+ (DFTips *)showHUDOnWindowWithLabel:(NSString *)labelText
                               color:(UIColor *)color;

+ (DFTips *)showTransparentHUDWithLabel:(NSString *)labelText
                                 onView:(UIView *)view;

+ (DFTips *)showTransparentHUDOnWindowWithLabel:(NSString *)labelText
                                 labelTextColor:(UIColor *)textColor;

+ (DFTips *)showTransparentHUDOnWindowWithLabel:(NSString *)labelText;

+ (DFTips *)changeLabelText:(NSString *)labelText;

+ (DFTips *)changeDetailLabelText:(NSString *)labelText;

+ (void)removeHUD;

+ (void)removeHUDWithDelay:(float)time;

+ (void)removeHUDWithDelay:(float)time
                completion:(TipsCompletion)completion;

+ (void)showText:(NSString *)text
          onView:(UIView *)view
           delay:(float)time;

+ (void)showText:(NSString *)text
          onView:(UIView *)view
           delay:(float)time
      completion:(TipsCompletion)completion;

+ (void)showText_1:(NSString *)text
            onView:(UIView *)view
             delay:(float)time;

+ (void)showDetailText:(NSString *)text
                onView:(UIView *)view
                 delay:(float)time;

+ (void)showDetailText:(NSString *)text
                onView:(UIView *)view
                 delay:(float)time
            completion:(TipsCompletion)completion;

+(void)showClearLayer;
+(void)showClearLayerDelay:(NSTimeInterval)time;

+(void)openWaittting:(NSString*)text delay:(NSTimeInterval)time;
+(void)closeWaitting:(NSTimeInterval)time;


@end
