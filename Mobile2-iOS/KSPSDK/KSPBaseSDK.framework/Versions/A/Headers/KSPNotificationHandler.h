//
//  KSPNotificationHandler.h
//  KSPSDK
//
//  Created by Di Chen on 2/3/14.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface KSPNotificationHandler : NSObject

+ (void) handle:(NSDictionary*)userInfo withApplicationState:(UIApplicationState)state;

@end
