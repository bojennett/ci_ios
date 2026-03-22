//
//  KSPDevice.h
//  KSPSDK
//
//  Created by Di Chen on 10/4/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface KSPDevice : NSObject

+(void) registerDeviceWithDeviceTokenData:(NSData*)deviceTokenData completion:(void(^)(BOOL success, NSError* error))completion;

+(void) unregisterDeviceWithCompletion:(void(^)(BOOL success, NSError* error))completion;

@end
