//
//  JL_LightManager.h
//  JL_BLEKit
//
//  Created by Li Fang on 2021/12/16.
//  Modify by EzioChan on 2023/03/16
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_FunctionBaseManager.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JL_Tools.h>


NS_ASSUME_NONNULL_BEGIN

@class JL_LightManager;

@protocol JLLightStatusPtl <NSObject>

-(void)jlLightStatus:(JL_LightManager *)lightManager;

@end


@interface JL_LightManager : JL_FunctionBaseManager

/// Whether the current device supports light settings
@property(nonatomic,assign)BOOL isSupportLight;

/// 0: off 1: on 2: setting mode (color/blink/scene)
@property (assign,nonatomic) JL_LightState      lightState;

// 0: color 1: blink 2: scene
@property (assign,nonatomic) JL_LightMode       lightMode;

/// Light red
@property (assign,nonatomic) uint8_t            lightRed;

/// Light green
@property (assign,nonatomic) uint8_t            lightGreen;

/// Light blue
@property (assign,nonatomic) uint8_t            lightBlue;

/// Blink mode Index
@property (assign,nonatomic) JL_LightFlashModeIndex lightFlashIndex;

/// Blink frequency Index
@property (assign,nonatomic) JL_LightFlashModeFrequency lightFrequencyIndex;

/// Scene mode Index
@property (assign,nonatomic) JL_LightSceneMode  lightSceneIndex;

// Hue, range 0-360
@property (assign,nonatomic) uint16_t           lightHue;

// Saturation, 0-100
@property (assign,nonatomic) uint8_t            lightSat;

// Brightness, 0-100
@property (assign,nonatomic) uint8_t            lightLightness;

/// State update delegate
@property (weak,nonatomic)id<JLLightStatusPtl> delegate;


/// Get light settings, returned through the delegate
-(void)cmdGetLightStatus;
/**
 *  Set the light
 *  @param lightState light state
 *  @param lightMode light mode
 *  @param red red color value
 *  @param green green color value
 *  @param blue blue color value
 *  @param flashIndex flash mode index
 *  @param flashFreqIndex flash frequency
 *  @param sceneIndex scene mode
 *  @param hue hue, range 0-360
 *  @param saturation saturation, 0-100
 *  @param lightness lightness, 0-100
 */
-(void)cmdSetState:(JL_LightState)lightState
              Mode:(JL_LightMode)lightMode
               Red:(uint8_t)red
             Green:(uint8_t)green
              Blue:(uint8_t)blue
         FlashInex:(JL_LightFlashModeIndex)flashIndex
         FlashFreq:(JL_LightFlashModeFrequency)flashFreqIndex
        SceneIndex:(JL_LightSceneMode)sceneIndex
               Hue:(uint16_t)hue
        Saturation:(uint8_t)saturation
         Lightness:(uint8_t)lightness;

@end

NS_ASSUME_NONNULL_END
