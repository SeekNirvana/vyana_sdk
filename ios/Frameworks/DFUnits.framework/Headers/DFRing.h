//
//  DFRing.h
//  libDVRunning
//
//  Created by DFung on 2017/7/13.
//  Copyright © 2017 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DFRing : NSObject
@property(assign,nonatomic)int32_t len_total;


/**
 *  Purpose: remaining capacity of the [Ring Buffer]
 *  @return  uint32_t   Capacity
 */
-(uint32_t)ringUsable;

/**
 *  Purpose: create a [Ring Buffer]
 *  @param   size   Size of the circular buffer
 *  @return  BOOL   Whether creation succeeded
 */
-(BOOL)ringMakeSize:(int32_t)size;

/**
 *  Purpose: store data.
 *  @param   buf    Data address
 *  @param   size   Data size
 */
-(uint32_t)ringPut:(void*)buf Size:(uint32_t)size;

/**
 *  Purpose: get data.
 *  @param   buf    Data address
 *  @param   size   Data size
 */
-(uint32_t)ringGet:(void*)buf Size:(uint32_t)size;

/**
 *  Purpose: erase the data in the [Ring Buffer].
 */
-(void)ringClean;

/**
 *  Purpose: fully release the [Ring Buffer]
 */
-(void)ringRelease;

@end
