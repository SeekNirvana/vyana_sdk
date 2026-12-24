//
//  DFGzip.h
//  DFUnits
//
//  Created by DFung on 2016/12/13.
//  Copyright © 2016 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DFGzip : NSObject


/**
 *  Gzip decompression (Need Include => libz.1.2.8.tbd)
 */
+(NSData *)uncompressZippedData:(NSData *)compressedData;

/**
 *  Gzip compression (Need Include => libz.1.2.8.tbd)
 */
+(NSData *)gzipData:(NSData *)pUncompressedData;


@end
