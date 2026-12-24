//
//  DFFile.h
//  DVRunning
//
//  Created by Mac on 15/11/13.
//  Copyright (c) 2015 DevinVon. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DFFile : NSObject
/**
 *  Purpose: create a file at an existing path.
 *  @param path  The path you like
 */
+(BOOL)createPath:(NSString*)path;

/**
 *  Purpose: [create] a file under the path you want.
 *  @param   sPath     System path
 *  @param   mPath     Intermediate path    -->> @"test1/test2/test3" <<--
 *  @param   file      File name
 */
+(NSString*)createOn:(NSSearchPathDirectory)sPath
          MiddlePath:(NSString*)mPath
                File:(NSString*)file;
/**
 *  Purpose: generate a file path string.
 *  @param   sPath     System path
 *  @param   mPath     Intermediate path    -->> @"test1/test2/test3" <<--
 *  @param   file      File name
 */
+(NSString*)listPath:(NSSearchPathDirectory)sPath
          MiddlePath:(NSString*)mPath
                File:(NSString*)file;
/**
 *  Purpose: [find] a file under the path you want.
 *  @param   sPath     System path
 *  @param   mPath     Intermediate path    -->> @"test1/test2/test3" <<--
 *  @param   file      File name
 */
+(NSString*)findPath:(NSSearchPathDirectory)sPath
          MiddlePath:(NSString*)mPath
                File:(NSString*)file;
/**
 *  Purpose: convert bytes to KB,MB,GB
 *  @param   byte   How many bytes?
 */
+(NSString*)fileByte:(long long)byte;

/**
 *  Purpose: rename.
 *  @param   oldName     Old file (path)    -->> @"test1/test2/test3" <<--
 *  @param   NewName     New file (path)    -->> @"test1/test2/test3" <<--
 */
+(BOOL)renameOldName:(NSString*)oldName
             NewName:(NSString*)newName;
/**
 *  Purpose: delete a file.
 *  @param   path      File path
 */
+(BOOL)removePath:(NSString*)path;

/**
 *  Purpose: write data to a file (overwrite).
 *  @param   data      Data bytes
 *  @param   path      File path
 */
+(BOOL)writeData:(NSData*)data fillFile:(NSString*)path;

/**
 *  Purpose: write data to a file (at the end of the file).
 *  @param   data      Data bytes
 *  @param   path      File path
 */
+(void)writeData:(NSData*)data endFile:(NSString*)path;

/**
 *  Purpose: find a file in the bundle.
 *  @param   bundle    @"*.bundle"
 *  @param   file      File name
 */
+(NSString*)find:(NSString*)bundle File:(NSString*)file;

/**
 *  Purpose: find a file in the Project resources.
 * (First add the resource file to Copy Bundle Resources in the project.)
 *  @param   file      File name
 *  @return The path of the file.
 */
+(NSString*)find:(NSString *)file;

/**
 *  Purpose: parse a JSON file.
 *  @param   path      File path
 */
+(id)JsonPath:(NSString*)path;

/**
 *  Purpose: parse JSON data.
 *  @param   data      jsonData
 */
+(id)JsonData:(NSData*)data;

/**
 *  Purpose: read a string from a file.
 *  @param   path      File path
 */
+(NSString*)stringPath:(NSString*)path;

/**
 *  Purpose: file items in a folder.
 *  @param   path      Folder path
 */
+(NSArray*)subPaths:(NSString*)path;

/**
 *  Purpose: file size.
 *  @param   path      Folder path
 *  @return  The size of the file.
 */
+(long long)sizeOfFile:(NSString*)path;


@end
