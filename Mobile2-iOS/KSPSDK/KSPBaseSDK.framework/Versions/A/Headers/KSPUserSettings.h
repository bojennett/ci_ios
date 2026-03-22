//
//  KSPUserSettings.h
//  KSPSDK
//
//  Created by Di Chen on 10/29/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface KSPUserSettings : NSObject

@property (nonatomic, assign) BOOL geofenceEnabled;
@property (nonatomic, assign) BOOL pushKSPNotificationEnabled;
@property (nonatomic, assign) BOOL pushKSPPaymentProcessedEnabled;
@property (nonatomic, assign) BOOL emailKSPPaymentProcessedEnabled;

+ (KSPUserSettings*)sharedSettings;

@end
