/**
 * Des: 
 * author: Bob
 * date: 2022/11/29
 * Copyright: Jieli Technology
 */

#ifndef NATIVEAPPLICATION_JL_UFW_H
#define NATIVEAPPLICATION_JL_UFW_H


#include <stdio.h>
#include <string.h>
#include <stdlib.h>
//#include <android/log.h>
//#include <jni.h>
//
//#define tag "myJNI"
//#define logi(TAG, ...)  ((void)__android_log_print(ANDROID_LOG_INFO, TAG, __VA_ARGS__))
//#define logw(TAG, ...)  ((void)__android_log_print(ANDROID_LOG_WARN, TAG, __VA_ARGS__))
//#define loge(TAG, ...)  ((void)__android_log_print(ANDROID_LOG_ERROR, TAG, __VA_ARGS__))

int parse_fw_info(const char *data, int size, uint8_t *resultBuff, uint32_t buffSize);
#define     BIT(n)	            (1 << n)

// for FW file
enum eFW_FILE_TYPE {

    FILE_TYPE_FW_FLASH_BIN = 0,     // FLASH file, first FLASH block data
    FILE_TYPE_FW_OTP_BIN = 1,       // OTP file
    FILE_TYPE_FW_INFO_LOG = 2,      // Description information saved in the FW file
    FILE_TYPE_FW_BURN_CFG = 3,      // Programmer configuration file
    FILE_TYPE_FW_SCRIPT_DATA = 4,   // Script data to execute when the programmer packages the programmer download file
    FILE_TYPE_FW_SRC = 5,           // Code files that need to be saved in the FW file; FW file viewers/editors cannot display this data
    FILE_TYPE_FW_NAME_BIN = 6,      // FW file used for upgrading the name, now obsolete
    FILE_TYPE_FW_OTP_VER_BIN = 7,   // OTP maskrom version
    FILE_TYPE_FW_OTPCFG_BIN = 8,    // OTP configuration information
    FILE_TYPE_FW_OTP_CHIP_CONTROL_BIN = 9,  // OTP chip control information

    FILE_TYPE_FW_OTP_MINI_UBOOT = 0xA,      // MINI UBOOT file programmed into OTP
    FILE_TYPE_FW_OTP_FIX_UBOOT = 0xB,       // FIX UBOOT file programmed into OTP
    FILE_TYPE_FW_FLASH_2_BIN = 0xC,         // Second FLASH block data
    FILE_TYPE_FW_BR18_EFUSE_CONFIG_BIN = 0xD,   // BR18 24BIT EFUSE configuration data
    FILE_TYPE_FW_RESOURCE_FILE = 0xE,           // Resource file
    FILE_TYPE_FW_2018KEY_INFO = 0xF,        // New KEY information from 2018

    FILE_TYPE_FW_BURNER_CUSTOMER_DATA = 0x10,       // 1-to-8 programmer user information
    FILE_TYPE_FW_BURNER_DV15_FLASH_BIN = 0x11,         // 1-to-8 programmer first FLASH block data
    FILE_TYPE_FW_BURNER_APP_FLASH_BIN = 0x12,         // 1-to-8 programmer second FLASH block data
    FILE_TYPE_FW_BURNER_DATA_FLASH_BIN = 0x13,         // 1-to-8 programmer third FLASH block data
    FILE_TYPE_FW_BURNER_BR21_FLASH_BIN = 0x14,         // 1-to-8 programmer fourth FLASH block data

    FILE_TYPE_FW_FLASH_BIN_2 = 0x20,        // File downloaded to the first FLASH block; the download tool downloads either FILE_TYPE_FW_FLASH_BIN or FILE_TYPE_FW_FLASH_BIN_2 depending on conditions
    FILE_TYPE_FW_FLASH_BIN_3,
    FILE_TYPE_FW_FLASH_BIN_4,

    FILE_TYPE_FW_LOADER_BIN = 0x31,   // Packaged LOADER program code

    FILE_TYPE_FW_TEST_BOX_OTA_BIN = 0x64,   // ota.bin used by the test box

    FILE_TYPE_FW_3RD_DATA_FILE = 0x71, // Third-party programming data

    FILE_TYPE_FW_OTA_TARGET_DEVICE_INFO = 0xA0,
    FILE_TYPE_FW_BURN_COUNT_LIMIT = 0xA1,   // Programming authorization information

    FILE_TYPE_FW_ADDITIONAL_FILE = 0xEE,  // Additional file, its purpose is determined by the programmer based on the name
    FILE_TYPE_FW_PASSTHROUGH_DATA = 0xEF,  // AC691X BTIF data
    // Data that exists only in the FW file
    FILE_TYPE_FW_HIDDEN_CFG_BIN = 0xFA,
    FILE_TYPE_FW_INVISIBLE_DATA = 0xFB,    // Hidden data saved in the FW file, FW file viewers/editors cannot display this data
    FILE_TYPE_FW_VISIBLE_DATA = 0xFE,   // HEX data saved only in the FW file

    FILE_TYPE_FW_TAIL = 0xFF,           // FW file tail identifier
};

typedef struct U16BIT
{
    unsigned char b0 : 1;
    unsigned char b1 : 1;
    unsigned char b2 : 1;
    unsigned char b3 : 1;
    unsigned char b4 : 1;
    unsigned char b5 : 1;
    unsigned char b6 : 1;
    unsigned char b7 : 1;
    unsigned char b8 : 1;
    unsigned char b9 : 1;
    unsigned char b10 : 1;
    unsigned char b11 : 1;
    unsigned char b12 : 1;
    unsigned char b13 : 1;
    unsigned char b14 : 1;
    unsigned char b15 : 1;

} U16BIT;
typedef union UBIT16
{
    U16BIT bits;
    uint16_t val;
} UBIT16;

typedef struct stRES_FILE_HEAD {
    uint32_t u32Tag;
    uint16_t u16Crc;
    uint16_t u16CrcOfItems;
    uint32_t u32Len;
    uint16_t u16Count;
    uint16_t u16Res;
    uint8_t u8Res16[16];
}RES_FILE_HEAD;

typedef struct stRES_CONFIG_ITEM {
    uint16_t u16Index;
    uint16_t u16Type;
    uint32_t u32Addr;
    uint32_t u32Len;
    uint16_t u16CrcOfData;
    uint16_t u16Res;
    char szName[16];
}RES_CONFIG_ITEM;
static uint16_t m_u16ChipKey = 0xFFFF;
static uint16_t m_u16DefaultKey = 0xFFFF;


#pragma pack(1)
#define JL_FILE_ITEM_NAME_MAX_LEN 16
#define JL_CHIP_KEY_ENC_LENGTH 32

typedef struct stUFW_SYD_HEAD_V1 {
    uint16_t u16Crc;          // crc16 for this struct
    uint16_t u16CrcOfSydFileHead;
    uint32_t u32FileLength;  // file length
    uint16_t u16FileCount;   // Number of subfiles contained in this FW file
    uint16_t u16Version;
    uint32_t u32Res;
    char    szChipName[16]; // Chip type corresponding to this FW file, such as AC690X, AC691X
    uint32_t u32Res2[4];
    uint32_t u32Res3[4];
}UFW_SYD_HEAD_V1;

typedef struct stUFW_FILE_HEAD_V1 {
    uint8_t u8FileType;              // File type
    uint8_t u8Res;                   // Reserved
    uint16_t u16Index;               // File index number
    uint16_t u16Crc;                 // Check code of the plaintext data
    uint16_t u16Version;             // Version of this structure
    uint32_t u32Addr;                // Address
    uint32_t u32Length;              // Data length
    uint32_t u32AllLength;           // Data length + tail-aligned data length
    uint32_t u32EncryptedAddr;       // Address offset of the encrypted data (relative to the u32Addr address)
    uint32_t u32EncryptedLength;     // Length of the encrypted data
    uint32_t u32Res;                 // Reserved
    uint32_t u64Res1[4];             // Reserved
    uint32_t u64Res2[4];             // Reserved
    char name[JL_FILE_ITEM_NAME_MAX_LEN];

}UFW_FILE_HEAD_V1;

typedef struct stJL_FILE_TAIL {
    char    szChipKey[JL_CHIP_KEY_ENC_LENGTH];      // 32   // Fixed position
    uint16_t u16ChipKeyCRC16;    // 34           // Fixed position
    uint8_t  u8Magic[6];         // 40           // Fixed position
    uint8_t  u8Res8[8];          // 48
    char    szTailChipName[6];      // 54           // Fixed position
    uint8_t  u8Reserv10[10];     // 64
}JL_FILE_TAIL;

typedef struct {
    char szName[3];
    char szVersion[3];
    uint8_t  u8Flag;
    uint8_t u8Res;
    uint32_t u32Crc;
    uint16_t u16Crc;
    uint16_t u16Res;
}JL_FLASH_BIN_TAIL;

typedef UFW_SYD_HEAD_V1 jl_ufw_syd_head;
typedef UFW_FILE_HEAD_V1 jl_ufw_file_head;
typedef JL_FILE_TAIL jl_ufw_tail;

typedef struct stJL_BR22_FLASH_HEAD {
    uint16_t u16Crc;             // Check code of the structure itself
    uint8_t  u8SizeForBurner;    // Size of the space reserved for the programmer
    uint8_t  u8Version;          // FLASH FS version number
    char vid[4];                // 4byte vid
    uint32_t u32FlashSize;       // FLASH size, calculated by isd_download
    uint8_t u8FsVersion;            // Type: br18/br22
    uint8_t u8BlockAlingnModulus;      // Alignment coefficient
    uint8_t u8Res;        // Reserved, may later be used to store the top-level directory offset and in-directory file offset information
    uint8_t u8SpecialOptFlag;    // Flag bits marking whether 2 flash formats need to be generated, currently only 1 bit is used; if special operations need flagging later, use other bits
    char pid[16];               // 16byte pid
}JL_BR22_FLASH_HEAD;










#pragma pack()


#endif //NATIVEAPPLICATION_JL_UFW_H
