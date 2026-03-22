//
//  CIAlertSoundPlayer.h
//  CIAppliance
//
//  Created by Di Chen on 10/17/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CIAlertSoundPlayer : NSObject

+ (void) play;

+ (void) play:(NSString*)fileName;
+ (void) stop;
@end
