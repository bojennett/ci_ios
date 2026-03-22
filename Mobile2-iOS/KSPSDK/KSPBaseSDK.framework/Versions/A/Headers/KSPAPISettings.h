//
//  KSPAPISettings.h
//  KSPSDK
//
//  Created by Di Chen on 10/3/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface KSPAPISettings : NSObject

@property (nonatomic, retain) NSString *apiKey;
@property (nonatomic, retain) NSString *apiSecret;
@property (nonatomic, retain) NSString *endPoint;
@property (nonatomic, retain) NSString *domainKey;

@property (nonatomic, retain) NSString * appAuth;

+ (KSPAPISettings*)sharedSettings;

- (void) configWithApiKey:(NSString*)apiKey apiSecret:(NSString*)apiSecret endPoint:(NSString*)endPoint domainKey:(NSString*)domainKey;
@end
