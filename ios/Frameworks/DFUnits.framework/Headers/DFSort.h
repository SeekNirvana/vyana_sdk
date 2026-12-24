//
//  DFSort.h
//  DFUnits
//
//  Created by DFung on 16/1/29.
//  Copyright © 2016 DFung. All rights reserved.
//


#import <Foundation/Foundation.h>
#include <stdio.h>





@interface DFSort : NSObject

void DescendingSort(int* arr,int left, int right);
void AscendingSort(int* arr,int left, int right);


/**
 *  Shuffle the order of an array.
 *  @param   array
 */
+(NSArray*)arrayRandom:(NSArray*)array;


@end


