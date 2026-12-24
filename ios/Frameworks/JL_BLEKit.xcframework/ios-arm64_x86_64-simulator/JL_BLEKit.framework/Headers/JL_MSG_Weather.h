//
//  JL_MSG_Weather.h
//  JL_BLEKit
//
//  Created by EzioChan on 2021/5/13.
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

 
typedef NS_ENUM(UInt8, JLWeatherType) {
    /// Sunny
    JLWeatherTypeSunny = 0x00,
    /// Few clouds
    JLWeatherTypeCloudLess,
    /// Partly cloudy
    JLWeatherTypePartlyCloudy,
    /// Cloudy
    JLWeatherTypeCloudiness,
    /// Overcast
    JLWeatherTypeOvercastSky,
    /// Windy/moderate breeze/fresh breeze/gentle breeze
    JLWeatherTypeBreeze,
    /// Calm
    JLWeatherTypeCalmWind,
    /// Strong wind/strong breeze/near gale/fresh gale
    JLWeatherTypeHighWind,
    /// Hurricane/violent storm
    JLWeatherTypeHurricane,
    /// Tropical storm/storm
    JLWeatherTypeTropicalStorm,
    /// Haze/moderate haze/heavy haze/severe haze
    JLWeatherTypeHaze,
    /// Showers
    JLWeatherTypeShower,
    /// Thunder showers
    JLWeatherTypeThunderShower,
    /// Thunder showers with hail
    JLWeatherTypeHallThunderShower,
    /// Rain/light rain/drizzle/fine rain/light to moderate rain
    JLWeatherTypeLightRain,
    /// Moderate rain/moderate to heavy rain
    JLWeatherTypeModerateRain,
    /// Heavy rain/heavy rain to rainstorm
    JLWeatherTypeHeavyRain,
    /// Rainstorm/rainstorm to heavy rainstorm
    JLWeatherTypeDownpour,
    /// Heavy rainstorm/heavy to extraordinary rainstorm
    JLWeatherTypeExtraordinaryRainstorm,
    /// Extraordinary rainstorm
    JLWeatherTypeHeavyDownpour,
    /// Heavy showers
    JLWeatherTypeStrongRainShower,
    /// Severe thunder showers
    JLWeatherTypeStrongThunderShower,
    /// Extreme rainfall
    JLWeatherTypeExtremeRainfall,
    /// Sleet/shower sleet/freezing rain/rain and snow
    JLWeatherTypeRainySnowy,
    /// Snow
    JLWeatherTypeSnowy,
    /// Snow showers
    JLWeatherTypeSnowShower,
    /// Light snow/light to moderate snow
    JLWeatherTypeLightSnow,
    /// Moderate snow/moderate to heavy snow
    JLWeatherTypeModerateSnow,
    /// Heavy snow/heavy snow to snowstorm
    JLWeatherTypeHeavySnow,
    /// Snowstorm
    JLWeatherTypeSnowstorm,
    /// Floating dust
    JLWeatherTypeDust,
    /// Blowing sand
    JLWeatherTypeblowingSand,
    /// Sandstorm
    JLWeatherTypedustStorm,
    /// Severe sandstorm
    JLWeatherTypeSevereSandstorm,
    /// Tornado
    JLWeatherTypeTornado,
    /// Fog/mist/dense fog/very dense fog/extremely dense fog
    JLWeatherTypeFog,
    /// Unknown
    JLWeatherTypeUnknow,
    /// Cold
    JLWeatherTypeCold,
    /// Unknown 2
    JLWeatherTypeUnknown1,
    
};

typedef NS_ENUM(UInt8, JLWindDirectionType) {
    /// No wind direction
    JLWindDirectionTypeNone = 0x00,
    /// East
    JLWindDirectionTypeEast,
    /// South
    JLWindDirectionTypeSouth,
    /// West
    JLWindDirectionTypeWest,
    /// North
    JLWindDirectionTypeNorth,
    /// Southeast
    JLWindDirectionTypeEastSouth,
    /// Northeast
    JLWindDirectionTypeEastNorth,
    /// Northwest
    JLWindDirectionTypeWestNorth,
    /// Southwest
    JLWindDirectionTypeWestSouth,
    /// Variable
    JLWindDirectionTypeUnknow
};

@interface JL_MSG_Weather : NSObject

/// Province
@property(nonatomic,strong)NSString *province;
/// City
@property(nonatomic,strong)NSString *city;
/// Weather code
@property(nonatomic,assign)JLWeatherType code;
/// Temperature
@property(nonatomic,assign)NSInteger temperature;
/// Humidity
@property(nonatomic,assign)NSInteger humidity;
/// Wind direction code
@property(nonatomic,assign)JLWindDirectionType direction;
/// Wind force
@property(nonatomic,assign)NSInteger wind;
/// Time
@property(nonatomic,strong)NSDate *date;


-(NSData *)beData;

@end

NS_ASSUME_NONNULL_END
