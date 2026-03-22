//
//  CIDNSResolver.h
//  CIAppliance
//
//  Created by Igor Vasilev on 1/5/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface CIDNSResolver : NSObject

- (void) fetchTXTRecordsForHost:(nonnull NSString*)host withCompletionHandler:(void(^_Nonnull)( NSDictionary<NSString*, NSString*>* _Nonnull ))handler;

@end
