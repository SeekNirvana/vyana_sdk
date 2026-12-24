//
//  JLModel_Device.h
//  JL_BLEKit
//
//  Created by JieLi Technology on 2021/10/15.
//  Modify by EzioChan on 2023/03/16
//  Copyright © 2021 www.zh-jieli.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <JL_BLEKit/JL_TypeEnum.h>
#import <JL_BLEKit/JLModel_Flash.h>
#import <JL_BLEKit/JLModel_ANC.h>
#import <JL_BLEKit/JLModel_RTC.h>
#import <JL_BLEKit/JLModel_FM.h>
#import <JL_BLEKit/JLModel_File.h>
#import <JL_BLEKit/JLModel_EQ.h>
#import <JL_BLEKit/JLDhaFitting.h>
#import <JL_OTALib/JL_OTALib.h>
#import <JL_BLEKit/JLModelCardInfo.h>
#import <JL_BLEKit/JLModelDevFunc.h>


NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(UInt8, JL_DevicePlatform) {
    JL_DevicePlatformTuring         = 0,    // Applies to [Turing]
    JL_DevicePlatformDeepbrain      = 1,    // Applies to [Deepbrain]
    JL_DevicePlatformUnknown,
};
typedef NS_ENUM(UInt8, JL_SDKType) {
    JL_SDKTypeAI                    = 0x0,    //AI SDK  AC692x
    JL_SDKTypeST                    = 0x1,    // Standard SDK AC692x
    JL_SDKType693xTWS               = 0x2,    //TWS
    JL_SDKType695xSDK               = 0x3,    //
    JL_SDKType697xTWS               = 0x4,    //TWS
    JL_SDKType696xSB                = 0x5,    //696x_soundbox
    JL_SDKType696xTWS               = 0x6,    //TWS
    JL_SDKType695xSC                = 0x7,    //695x_sound_card
    JL_SDKType695xWATCH             = 0x8,    //BR23 Watch
    JL_SDKType701xWATCH             = 0x9,    //BR28 Watch
    JL_SDKTypeManifestEarphone      = 0x0A,   //ManifestEarphone
    JL_SDKTypeManifestSoundbox      = 0x0B,   //ManifestSoundbox
    JL_SDKTypeChargingCase          = 0x0C,   // ChargingCase color screen charging case
    JL_SDKType707nWATCH             = 0x0D,   //707N Watch
    JL_SDKTypeUnknown,
};
typedef NS_ENUM(UInt8, JL_FunctionCode) {
    JL_FunctionCodeBT               = 0,    //BT
    JL_FunctionCodeMUSIC            = 1,    // Music
    JL_FunctionCodeRTC              = 2,    // Alarm
    JL_FunctionCodeLINEIN           = 3,    //LineIn
    JL_FunctionCodeFM               = 4,    //FM
    JL_FunctionCodeLIGHT            = 5,    //LIGHT
    JL_FunctionCodeFMTX             = 6,    // Transmit frequency point
    JL_FunctionCodeEQ               = 7,    //EQ
    JL_FunctionCodeSPDIF            = 8,    //SPDIF
    JL_FunctionCodePCServer         = 9,    //PCServer
    JL_FunctionCodeCOMMON           = 0xff, // General
};

typedef NS_ENUM(UInt8, JL_FCmdMusic) {
    JL_FCmdMusicPP                  = 0x01, // PP button
    JL_FCmdMusicPREV                = 0x02, // Previous track
    JL_FCmdMusicNEXT                = 0x03, // Next track
    JL_FCmdMusicMODE                = 0x04, // Switch playback mode
    JL_FCmdMusicEQ                  = 0x05, //EQ
    JL_FCmdMusicFastBack            = 0x06, // Rewind
    JL_FCmdMusicFastPlay            = 0x07, // Fast forward
};

typedef NS_ENUM(UInt8, JL_OtaBleAllowConnect) {
    JL_OtaBleAllowConnectYES        = 0,    // OTA allows BLE connection
    JL_OtaBleAllowConnectNO         = 1,    // OTA forbids BLE connection
    JL_OtaBleAllowConnectUnknow     = 2,    // Undefined
};
typedef NS_ENUM(UInt8, JL_BLEOnly) {        // Whether only BLE is supported
    JL_BLEOnlyNO                    = 0,    // No
    JL_BLEOnlyYES                   = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_FasheEnable) {    // Whether there is a transmit mode
    JL_FasheEnableNO                = 0,    // No
    JL_FasheEnableYES               = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_FasheType) {      // Whether it is currently in transmit mode
    JL_FasheTypeNO                  = 0,    // No
    JL_FasheTypeYES                 = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_MD5Type) {        // Whether MD5 check is supported
    JL_MD5TypeNO                    = 0,    // No
    JL_MD5TypeYES                   = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_GameType) {       // Whether it is in game mode
    JL_GameTypeNO                   = 0,    // No
    JL_GameTypeYES                  = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_SearchType) {     // Whether find device is supported
    JL_SearchTypeNO                 = 0,    // No
    JL_SearchTypeYES                = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_KaraokeType) {    // Whether karaoke is supported
    JL_KaraokeTypeNO                = 0,    // No
    JL_KaraokeTypeYES               = 1,    // Yes
};
typedef NS_ENUM(UInt8,JL_KaraokeEQType){    // Whether the app is forbidden to adjust the device sound effects
    JL_KaraokeEQTypeNO              = 0,    // Not forbidden
    JL_KaraokeEQTypeYES             = 1,    // Forbidden
};
typedef NS_ENUM(UInt8,JL_FlashType){        // Whether external Flash is supported
    JL_FlashTypeNO                  = 0,    // Not supported
    JL_FlashTypeYES                 = 1,    // Supported
};
typedef NS_ENUM(UInt8,JL_AncType){          // Whether ANC is supported
    JL_AncTypeNO                    = 0,    // Not supported
    JL_AncTypeYES                   = 1,    // Supported
};
typedef NS_ENUM(UInt8, JL_AudioFileType) {  // Whether audio file transfer is supported
    JL_AudioFileTypeNO              = 0,    // No
    JL_AudioFileTypeYES             = 1,    // Yes
};
typedef NS_ENUM(UInt8, JL_FileSubcontractTransferCrc16Type){// Whether packetized file transfer supports the crc16 method
    JL_FileSubcontractTransferCrc16TypeNO      = 0,    // Not supported
    JL_FileSubcontractTransferCrc16TypeYES     = 1,    // Supported
};
typedef NS_ENUM(UInt8, JL_ReadFileInNewWayType){       // Whether to read the firmware file in the new way
    JL_ReadFileInNewWayTypeNO                  = 0,    // Not supported
    JL_ReadFileInNewWayTypeYES                 = 1,    // Supported
};

typedef NS_ENUM(UInt8, JL_SmallFileWayType){           // Whether small file transfer is supported
    JL_SmallFileWayTypeNO                      = 0,    // Not supported
    JL_SmallFileWayTypeYES                     = 1,    // Supported
};

typedef NS_ENUM(UInt8,JL_CALLType) {
    JL_CALLType_OFF                 = 0,    // Idle
    JL_CALLType_ON                  = 1,    // In a call
};

typedef NS_ENUM(UInt8, JL_LightState) {
    JL_LightStateClose          = 0x00, // Off
    JL_LightStateOpen           = 0x01, // On
    JL_LightStateSetting        = 0x02, // Setting mode
};
typedef NS_ENUM(UInt8, JL_LightMode) {
    JL_LightModeNormal          = 0x00, // Color mode
    JL_LightModeFlash           = 0x01, // Blink mode
    JL_LightModeScene           = 0x02, // Scene mode
};
typedef NS_ENUM(UInt8, JL_LightFlashModeIndex) {
    JL_LightModeIndexColorfulFlash          = 0x00, // Seven-color blink
    JL_LightModeIndexRedFlash               = 0x01, // Red blink
    JL_LightModeIndexOrangeFlash            = 0x02, // Orange blink
    JL_LightModeIndexYeallowFlash           = 0x03, // Yellow blink
    JL_LightModeIndexGreenFlash             = 0x04, // Green blink
    JL_LightModeIndexCyanFlash              = 0x05, // Cyan blink
    JL_LightModeIndexBlueFlash              = 0x06, // Blue blink
    JL_LightModeIndexPurpleFlash            = 0x07, // Purple blink
};

typedef NS_ENUM(UInt8, JL_LightFlashModeFrequency) {
    JL_LightFlashModeFrequencyFast          = 0x00, // Fast blink
    JL_LightFlashModeFrequencySlow          = 0x01, // Slow blink
    JL_LightFlashModeFrequencyNormal        = 0x02, // Gentle blink
    JL_LightFlashModeFrequencyMusic         = 0x03, // Music blink
};

typedef NS_ENUM(UInt8, JL_LightSceneMode) {
    JL_LightSceneModeRainbow                = 0x00, // Rainbow
    JL_LightSceneModeHeartbeat              = 0x01, // Heartbeat
    JL_LightSceneModeCandlelight            = 0x02, // Candlelight
    JL_LightSceneModeNightLight             = 0x03, // Night light
    JL_LightSceneModeStage                  = 0x04, // Stage
    JL_LightSceneModeDiffuseColourBreathing = 0x05, // Multicolor breathing
    JL_LightSceneModeDiffuseRedBreathing    = 0x06, // Red breathing
    JL_LightSceneModeDiffuseGreenBreathing  = 0x07, // Green breathing
    JL_LightSceneModeDiffuseBlueBreathing   = 0x08, // Blue breathing
    JL_LightSceneModeGreenMood              = 0x09, // Green mood
    JL_LightSceneModeSettingSunView         = 0x10, // Sunset scenery
    JL_LightSceneModeMusicRhythm            = 0x11, // Music rhythm
};

typedef NS_ENUM(UInt8, JL_FileHandleType) {     // File handle
    JL_FileHandleTypeSD_0                 = 0,    //SD_0
    JL_FileHandleTypeSD_1                 = 1,    //SD_1
    JL_FileHandleTypeFLASH                = 2,    //FLASH
    JL_FileHandleTypeUSB                  = 3,    //USB
    JL_FileHandleTypeLineIn               = 4,    //LineIn
    JL_FileHandleTypeFLASH2               = 5,    //FLASH2
    JL_FileHandleTypeFLASH3               = 6,    //FLASH3
    JL_FileHandleTypeReservedArea         = 7,    //ReservedArea
};

typedef NS_ENUM(UInt8, JL_MusicMode) {
    JL_MusicModeLoopAll             = 0x01, // Repeat all
    JL_MusicModeLoopDevice          = 0x02, // Repeat single device
    JL_MusicModeLoopOne             = 0x03, // Repeat single track
    JL_MusicModeRandomDevice        = 0x04, // Shuffle single device
    JL_MusicModeLoopFolder          = 0x05, // Repeat folder
};

typedef NS_ENUM(UInt8, JL_MusicStatus) {
    JL_MusicStatusPlay              = 0x01, // Play
    JL_MusicStatusPause             = 0x00, // Pause
};

typedef NS_ENUM(UInt8, JL_EQType) {         // EQ band count type
    JL_EQType10                     = 0,    // Fixed 10-band
    JL_EQTypeMutable                = 1,    // Dynamic EQ bands
};

//---------------------------------------------------------//
#pragma mark - RTC
typedef NS_ENUM(UInt8, JL_RTCAlarmType) {   // Whether alarm ring settings are supported
    JL_RTCAlarmTypeNO               = 0,    // Not supported
    JL_RTCAlarmTypeYES              = 1,    // Supported
};
//---------------------------------------------------------//
#pragma mark - LINEIN
typedef NS_ENUM(UInt8, JL_LineInStatus) {
    JL_LineInStatusPause            = 0x00, // Pause
    JL_LineInStatusPlay             = 0x01, // Play
    JL_LineInStatusUnknown,
};
//---------------------------------------------------------//
#pragma mark - FM
typedef NS_ENUM(UInt8, JL_FMStatus) {
    JL_FMStatusPause                = 0x01, // Play
    JL_FMStatusPlay                 = 0x02, // Pause
    JL_FMStatusSearching            = 0x03, // Searching
    JL_FMStatusUnknown,
};
typedef NS_ENUM(UInt8, JL_FMMode) {
    JL_FMMode875Mhz                 = 0x00, //87.5-108.0Mhz
    JL_FMMode760Mhz                 = 0x01, //76.5-108.0Mhz
    JL_FMModeUnknown,
};

typedef NS_ENUM(UInt8,JL_ReverberationType) {
    JL_ReverberationTypeNormal      = 0,     // Reverb
    JL_ReverberationTypeDynamic     = 1,     // Limiter
};


@interface JLModel_Device : NSObject<NSCopying>

/// Device UUID
@property (copy,  nonatomic) NSString           *mBLE_UUID;

/// Protocol version
@property (copy,  nonatomic) NSString           *versionProtocol;

/// Firmware version
@property (copy,  nonatomic) NSString           *versionFirmware;

/// Maximum send size of a single firmware packet, the maximum the APP can receive at once
@property (assign,nonatomic) NSInteger          getMtu;

/// Maximum receive size of a single firmware packet (MaxMtu), the maximum the APP can send at once
@property (assign,nonatomic) NSInteger          sendMtu;

/// SDK type
@property (assign,nonatomic) JL_SDKType         sdkType;

/// Battery level 0~9
@property (assign,nonatomic) NSUInteger         battery;

/// Whether volume sync is supported
@property (assign,nonatomic) BOOL               isSyncVoice;

/// Minimum battery level allowed for resource upgrade / OTA
@property (assign,nonatomic) NSInteger          lowBattery;

/// Current volume
@property (assign,nonatomic) NSUInteger         currentVol;

/// Maximum volume
@property (assign,nonatomic) NSUInteger         maxVol;

/// Classic Bluetooth address
@property (copy,  nonatomic) NSString           *btAddr;

/// Platform serial number
@property (copy,  nonatomic) NSString           *license;

/// Platform type (Turing, Deepbrain)
@property (assign,nonatomic) JL_DevicePlatform  platform;

/// Classic Bluetooth status
@property (assign,nonatomic) JL_DeviceBTStatus  btStatus;

///BIT(0):BT BIT(1):MUSIC BIT(2):RTC
@property (assign,nonatomic) uint32_t           function __deprecated_msg("Deprecated, use deviceFuncs instead");

/// Current mode
@property (assign,nonatomic) JL_FunctionCode    currentFunc;

/// Whether USB, SD, LineIn and internet radio are online
@property (assign,nonatomic) uint8_t            funcOnlineStatus;

/// Device function mode support
@property (strong,nonatomic) JLModelDevFunc     *deviceFuncs;

/// uboot version
@property (copy,  nonatomic) NSString           *versionUBoot;

/// Device single or dual backup
@property (assign,nonatomic) JL_Partition       partitionType __deprecated_msg("Deprecated, use JL_OTAManager instead");


/// Whether OTA using multiplexed space is supported
@property (assign,nonatomic) BOOL               isSupportReuseSpaceOTA __deprecated_msg("Deprecated, use JL_OTAManager instead");


/// OTA status
@property (assign,nonatomic) JL_OtaStatus       otaStatus __deprecated_msg("Deprecated, use JL_OTAManager instead");

/// Earphone single backup: whether a forced upgrade is needed
@property (assign,nonatomic) JL_OtaHeadset      otaHeadset __deprecated_msg("Deprecated, use JL_OTAManager instead");

/// Watch resources: whether a forced upgrade is needed
@property (assign,nonatomic) JL_OtaWatch        otaWatch __deprecated_msg("Deprecated, use JL_OTAManager instead");

/// Whether resources need a forced upgrade
@property (assign,nonatomic) JLOtaSourcesExtendMode   otaSourceMode __deprecated_msg("Deprecated, use JL_OTAManager instead");


/// Vendor ID
@property (copy,  nonatomic) NSString           *pidvid;

/// Authorization Key
@property (copy,  nonatomic) NSString           *authKey;

/// Authorization Code
@property (copy,  nonatomic) NSString           *proCode;

/// Whether to download the BootLoader
@property (assign,nonatomic) JL_BootLoader      bootLoaderType;

/// Whether OTA allows BLE connection
@property (assign,nonatomic) JL_OtaBleAllowConnect otaBleAllowConnect;

/// Whether only BLE is supported
@property (assign,nonatomic) JL_BLEOnly         bleOnly;

/// ble Bluetooth address
@property (copy,  nonatomic) NSString           *bleAddr;

/// Whether transmit mode is supported
@property (assign,nonatomic) JL_FasheEnable     fasheEnable;

/// Whether it is currently in transmit mode
@property (assign,nonatomic) JL_FasheType       fasheType;

/// Whether MD5 firmware check is supported
@property (assign,nonatomic) JL_MD5Type         md5Type;

/// Whether it is in game mode
@property (assign,nonatomic) JL_GameType        gameType;

/// Whether game mode is supported
@property (assign,nonatomic) BOOL               isSupportGameModel;

/// Whether find device is supported
@property (assign,nonatomic) JL_SearchType      searchType;

/// Whether karaoke is supported
@property (assign,nonatomic) JL_KaraokeType     karaokeType;

/// Whether the app is forbidden to adjust the device sound effects
@property (assign,nonatomic) JL_KaraokeEQType   karaokeEQType;

/// Whether there is external flash
@property (assign,nonatomic) JL_FlashType       flashType;

/// Whether ANC is supported
@property (assign,nonatomic) JL_AncType         ancType;

/// Whether audio file transfer is supported
@property (assign,nonatomic) JL_AudioFileType   audioFileType;

/// Whether log retrieval is supported
@property (assign,nonatomic) BOOL               isSupportLog;

/// Whether hearing assist settings are supported
@property (assign,nonatomic) BOOL               isSupportDhaFitting;

/// Fitting information exchange: version, channel count, channel frequencies
///Fitting information interaction: version, channel number, channel frequency
@property (strong,nonatomic) DhaFittingInfo     *dhaFitInfo;

/// Target of fitting interrupt/start, limited to monitoring only
/// Fitting interrupted/opened object, only for listening
@property (strong,nonatomic) DhaFittingSwitch   *dhaFitSwitch;

/// Channel gain value array, left ear first then right ear, count matches that returned in the fitting information
/// Array of channel gain values, first left ear then right ear, the number is the same as the one returned in the fitting information
@property (strong,nonatomic) NSArray<NSNumber *> *dhaFittingList;

/// Whether getting the device configuration information is supported
@property (assign,nonatomic) BOOL               isSupportDevConfigInfo;

/// Whether adaptive ANC is supported
@property (assign,nonatomic) BOOL               isSupportAutoANC;

/// Bass
@property (assign,nonatomic) int                pitchLow;

/// Treble
@property (assign,nonatomic) int                pitchHigh;

/// External flash information
@property (copy,  nonatomic) JLModel_Flash      *flashInfo;

/// Stated in the device information: whether the external SD card / USB drive pins are multiplexed
/// Specify in the device information, whether the external SD card/U disk pins are multiplexed
@property (assign,nonatomic) BOOL               devPinMultiplex;


/*--- File INFO ---*/
/// Current file transfer handle
@property (assign,nonatomic) JL_FileHandleType        currentFileHandleType;
/// Whether packetized file transfer supports the crc16 method
@property (assign,nonatomic) JL_FileSubcontractTransferCrc16Type fileSubcontractTransferCrc16Type;
/// Whether to read the firmware file in the new way
@property (assign,nonatomic) JL_ReadFileInNewWayType readFileInNewWayType;
/// Whether to transfer as a small file
@property (assign,nonatomic) JL_SmallFileWayType smallFileWayType;

/*--- Common INFO ---*/
// MARK: - Storage information
/// Array of cards
@property (copy,  nonatomic) NSArray            *cardArray __attribute__((deprecated ( "Use the instance property cardArray of the JLModelCardInfo class instead, this property is about to become invalid")));
///USB   handle
@property (copy,  nonatomic) NSString           *handleUSB __attribute__((deprecated ( "Use the instance property usbHandle of the JLModelCardInfo class instead, this property is about to become invalid")));
///SD_0  handle
@property (copy,  nonatomic) NSString           *handleSD_0 __attribute__((deprecated ( "Use the instance property sd0Handle of the JLModelCardInfo class instead, this property is about to become invalid")));
///SD_1  handle
@property (copy,  nonatomic) NSString           *handleSD_1 __attribute__((deprecated ( "Use the instance property sd1Handle of the JLModelCardInfo class instead, this property is about to become invalid")));
///Flash handle
@property (copy,  nonatomic) NSString           *handleFlash __attribute__((deprecated ( "Use the instance property flashHandle of the JLModelCardInfo class instead, this property is about to become invalid")));
///Flash2 handle
@property (copy,  nonatomic) NSString           *handleFlash2 __attribute__((deprecated ( "Use the instance property flash2Handle of the JLModelCardInfo class instead, this property is about to become invalid")));

///Flash3 handle
@property (copy,  nonatomic) NSString           *handleFlash3 __attribute__((deprecated ( "Use the instance property flash3Handle of the JLModelCardInfo class instead, this property is about to become invalid")));

///USB    handle Data
@property (copy,  nonatomic) NSData             *handleUSBData __attribute__((deprecated ( "Use the instance property usbHandle of the JLModelCardInfo class instead, this property is about to become invalid")));
///SD_0   handle Data
@property (copy,  nonatomic) NSData             *handleSD_0Data __attribute__((deprecated ( "Use the instance property sd0Handle of the JLModelCardInfo class instead, this property is about to become invalid")));
///SD_1   handle Data
@property (copy,  nonatomic) NSData             *handleSD_1Data __attribute__((deprecated ( "Use the instance property sd1Handle of the JLModelCardInfo class instead, this property is about to become invalid")));
///Flash  handle Data
@property (copy,  nonatomic) NSData             *handleFlashData __attribute__((deprecated ( "Use the instance property flashHandle of the JLModelCardInfo class instead, this property is about to become invalid")));
///Flash2 handle Data
@property (copy,  nonatomic) NSData             *handleFlash2Data __attribute__((deprecated ( "Use the instance property flash2Handle of the JLModelCardInfo class instead, this property is about to become invalid")));

///Flash3 handle Data
@property (copy,  nonatomic) NSData             *handleFlash3Data __attribute__((deprecated ( "Use the instance property flash3Handle of the JLModelCardInfo class instead, this property is about to become invalid")));

/// Device storage information (card information)
@property (strong, nonatomic)JLModelCardInfo    *cardInfo;

/// Error reason
@property (copy,  nonatomic) NSString           *errReason;

/// Transmit frequency point
@property (assign,nonatomic) uint16_t           fmtxPoint;
/// 0x00: normal mode 0x01: transmit mode
@property (assign,nonatomic) uint8_t            mTWS_Mode;
/// 0x00: not connected   0x01: connected
@property (assign,nonatomic) uint8_t            mTWS_Status;
/// Address of the connected peripheral in transmit mode
@property (copy  ,nonatomic) NSString           *mTWS_Addr;
/// Current ANC mode
@property (copy  ,nonatomic) JLModel_ANC        *mAncModeCurrent;
/// ANC mode array
@property (copy  ,nonatomic) NSMutableArray     *mAncModeArray;
/// Call status
@property (assign,nonatomic) JL_CALLType        mCallType;

/// Supported reverb types
@property (strong,nonatomic) NSArray            *reverberationTypes;
/// Reverb switch
@property (assign,nonatomic) int                reverberationSwitchState;
/// Depth value
@property (assign,nonatomic) int                depthValue;
/// Reverb amount value
@property (assign,nonatomic) int                intensityValue;
/// Reverb amplitude value
@property (assign,nonatomic) int                dynamicLimiterValue;

// MARK: - Karaoke
/// Karaoke mask returned by the firmware
@property (assign,nonatomic)uint64_t kalaokMask __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SoundCardManager class instead, this property is about to become invalid")));

/// Karaoke frequency array
@property (strong,nonatomic)NSArray *mKaraokeMicFrequencyArray __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SoundCardManager class instead, this property is about to become invalid")));

/// Karaoke EQ array
@property (strong,nonatomic)NSArray *mKaraokeMicEQArray __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SoundCardManager class instead, this property is about to become invalid")));

// MARK: - EQ property list
/// EQ mode
@property (assign,nonatomic) JL_EQMode          eqMode __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SystemEQ class instead, this property is about to become invalid")));;
/// EQ parameter values (only applies when EQ Mode == CUSTOM)
@property (copy,  nonatomic) NSArray            *eqArray __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SystemEQ class instead, this property is about to become invalid")));;
/// Custom EQ
@property (copy,  nonatomic) NSArray            *eqCustomArray __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SystemEQ class instead, this property is about to become invalid")));;

/// EQ frequencies
@property (copy,  nonatomic) NSArray            *eqFrequencyArray __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SystemEQ class instead, this property is about to become invalid")));;
/// EQ band count type
@property (assign,nonatomic) JL_EQType          eqType __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SystemEQ class instead, this property is about to become invalid")));;

/// Array of EQ preset values, array element type-->[JLEQModel]
@property (strong,nonatomic) NSArray            *eqDefaultArray __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_SystemEQ class instead, this property is about to become invalid")));;

// MARK: - Light property list
/// 0: off 1: on 2: setting mode (color/blink/scene)
@property (assign,nonatomic) JL_LightState      lightState __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// 0: color 1: blink 2: scene
@property (assign,nonatomic) JL_LightMode       lightMode __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Light red
@property (assign,nonatomic) uint8_t            lightRed __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Light green
@property (assign,nonatomic) uint8_t            lightGreen __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Light blue
@property (assign,nonatomic) uint8_t            lightBlue __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Blink mode Index
@property (assign,nonatomic) JL_LightFlashModeIndex lightFlashIndex __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Blink frequency Index
@property (assign,nonatomic) JL_LightFlashModeFrequency lightFrequencyIndex __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Scene mode Index
@property (assign,nonatomic) JL_LightSceneMode  lightSceneIndex __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Hue, range 0-360
@property (assign,nonatomic) uint16_t           lightHue __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Saturation, 0-100
@property (assign,nonatomic) uint8_t            lightSat __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));
/// Brightness, 0-100
@property (assign,nonatomic) uint8_t            lightLightness __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_LightManager class instead, this property is about to become invalid")));


//MARK: -  BT INFO
@property (strong,nonatomic) NSString           *ID3_Title;
@property (strong,nonatomic) NSString           *ID3_Artist;
@property (strong,nonatomic) NSString           *ID3_AlBum;
@property (assign,nonatomic) uint8_t            ID3_Number;
@property (assign,nonatomic) uint16_t           ID3_Total;
@property (strong,nonatomic) NSString           *ID3_Genre;
@property (assign,nonatomic) uint32_t           ID3_Time;
/// 0x01: play 0x00: pause
@property (assign,nonatomic) uint8_t            ID3_Status;

@property (assign,nonatomic) uint32_t           ID3_CurrentTime;

//MARK: -  Music INFO
/// Playing state
@property (assign,nonatomic) JL_MusicStatus     playStatus __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Playback mode
@property (assign,nonatomic) JL_MusicMode       playMode __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Cluster number of the file currently playing
@property (assign,nonatomic) uint32_t           currentClus __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Current time
@property (assign,nonatomic) uint32_t           currentTime __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Total duration
@property (assign,nonatomic) uint32_t           tolalTime __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Current card
@property (assign,nonatomic) JL_CardType        currentCard __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Name
@property (copy,  nonatomic) NSString           *fileName __attribute__((deprecated ( "Use the instance property rtcVersion of the JLDevPlayerCtrl class instead, this property is about to become invalid")));

/// Directory browsing file types (supported decodable audio formats)
@property (copy,  nonatomic) NSString           *typeSupport;
    
//MARK: -  RTC INFO

/// RTC version
@property (assign,nonatomic) uint8_t             rtcVersion __attribute__((deprecated ( "Use the instance property rtcVersion of the JL_AlarmClockManager class instead, this property is about to become invalid")));

/// Whether alarm ring settings are supported
@property (assign,nonatomic) JL_RTCAlarmType     rtcAlarmType __attribute__((deprecated ( "Use the instance property rtcAlarmType of the JL_AlarmClockManager class instead, this property is about to become invalid")));

/// Device current time
@property (strong,nonatomic) JLModel_RTC         *rtcModel __attribute__((deprecated ( "Use the instance property rtcModel of the JL_AlarmClockManager class instead, this property is about to become invalid")));

/// Device alarm array
@property (strong,nonatomic) NSMutableArray      *rtcAlarms __attribute__((deprecated ( "Use the instance property rtcAlarms of the JL_AlarmClockManager class instead, this property is about to become invalid")));

/// Default ringtones
@property (strong,nonatomic) NSMutableArray      *rtcDfRings __attribute__((deprecated ( "Use the instance property rtcDfRings of the JL_AlarmClockManager class instead, this property is about to become invalid")));

//MARK: -  LineIn INFO

/// LineIn status
@property (assign,nonatomic) JL_LineInStatus    lineInStatus;


// MARK: - Fm mode
/// Fm status
@property (assign,nonatomic) JL_FMStatus        fmStatus;

/// Fm frequency band range
///76.5-108.0Mhz
///87.5-108.0Mhz
@property (assign,nonatomic) JL_FMMode          fmMode;

/// Current fm
@property (strong,nonatomic) JLModel_FM          *currentFm;

/// Fm list
@property (strong,nonatomic) NSArray            *fmArray;

//MARK: -  custom version info
/// Custom version information
@property(strong,nonatomic) NSData              *customizeInfo;


-(void)cleanMe;
+(void)observeModelProperty:(NSString*)prty Action:(SEL)action Own:(id)own __attribute__((deprecated("This method has been abandoned. You can use the system's KVO to monitor object changes.")));
+(void)removeModelProperty:(NSString*)prty Own:(id)own __attribute__((deprecated("This method has been abandoned. You can use the system's KVO to monitor object changes.")));

#pragma mark ---> Device information
-(void)deviceInfoData:(NSData*)infoData;

#pragma mark ---> Information for each mode
-(void)deviceModeInfoData:(NSData*)infoData;


@end

NS_ASSUME_NONNULL_END
