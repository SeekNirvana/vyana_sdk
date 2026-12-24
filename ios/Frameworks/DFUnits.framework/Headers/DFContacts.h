//
//  DFContacts.h
//  DFUnits
//
//  Created by DFung on 2018/4/19.
//  Copyright © 2018 DFung. All rights reserved.
//

#import <Foundation/Foundation.h>
//#define JL_CONTACTS_ENABLE

#ifdef JL_CONTACTS_ENABLE
#import <Contacts/Contacts.h>

@interface DFContacts : NSObject
/**
 *  keys: @[CNContactPhoneNumbersKey,   mobile number
 *          CNContactFamilyNameKey,     family name
 *          CNContactGivenNameKey       given name
 *          ...,nil ];  @see <Contacts/Contacts.h> has the details.
 *  Select the information you need.
 *
 *  contacts: returns NSArray<CNContact>.
 *  flag: 0=success, -1=user denied, -2=contacts access must be enabled in Settings, -3=invalid parameter;
 */
+(void)scanContactsWithKeys:(NSArray*)keys
                     Result:(void(^)(NSArray*contacts,
                                     int flag))result;

/**
 *  Simple parsing of contacts
 *  {@"FamilyName":@"...",
 *   @"GivenName":@"...",
 *   @"Phones":@[@"iphone":@"110",@"home":@"456",...]}
 */
+(NSDictionary*)openContact:(CNContact*)contact;

@end
#endif
