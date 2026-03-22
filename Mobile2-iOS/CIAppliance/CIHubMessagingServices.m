//
//  CIHubMessagingServices.m
//  CIAppliance
//
//  Created by Oren Leavitt on 6/4/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import "CIHubMessagingServices.h"
#import "NSData+Hex.h"
#import "CIAppliance-Swift.h"


#define HUB_API_REGISTRATION            @"api/registrations"
#define HUB_API_NOTIFICATION            @"api/notifications"


@implementation CIHubMessagingServices

+ (void) registerForHubNotificationsWithServerUrl:(NSURL* _Nonnull)serverUrl
									  deviceToken:(NSData* _Nonnull)deviceToken
									   completion:(void (^)(BOOL success, NSDictionary* response, NSError* error))completion
{
	[self transferDeviceToken:deviceToken
					 usingURL:serverUrl
				 withUniqueId:nil
					andSecret:nil
				   completion:completion];
}

+ (void) updateHubNotificationsWithServerUrl:(NSURL* _Nonnull)serverUrl
									uniqueId:(NSString* _Nonnull)uniqueId
									  secret:(NSString* _Nonnull)secret
								 deviceToken:(NSData* _Nonnull)deviceToken
								  completion:(void(^)(BOOL success, NSDictionary* response, NSError *error))completion
{
	[self transferDeviceToken:deviceToken
					 usingURL:serverUrl
				 withUniqueId:uniqueId
					andSecret:secret
				   completion:completion];
}

+ (void) transferDeviceToken:(NSData* _Nonnull)deviceToken
					usingURL:(NSURL* _Nonnull)URL
				withUniqueId:(NSString*)uniqueId
				   andSecret:(NSString*)secret
				  completion:(void (^)(BOOL success, NSDictionary* response, NSError* error))completion
{
	KeychainObjcWrapper* keychain = [[KeychainObjcWrapper alloc] init];
	KeychainObjcWrapperPayload* payload = [keychain retrieveActivationIdentifiersPayload];
	if(!payload.customerId || !payload.patientId)
	{
		completion(false, nil, [NSError errorWithDomain:@"" code:0 userInfo:@{@"reason" : @"Device is not activated"}]);//TODO: errors system should be improved
		return;
	}
	
	NSInteger customerId = payload.customerId.integerValue;
	NSString* patientId = payload.patientId;
	NSString* deviceId = payload.deviceId;
	
	URL = [URL URLByAppendingPathComponent:HUB_API_REGISTRATION];
	
	NSMutableArray* tags = @[[NSString stringWithFormat:@"maestro-customer-%d", customerId],
							 [NSString stringWithFormat:@"maestro-patientid-%@", patientId]].mutableCopy;
	if(deviceId)
		[tags addObject:[NSString stringWithFormat:@"maestro-device-%@", deviceId]];
	
	NSString* token = [deviceToken hex];
	
	NSString* application = @"HH-Mobile-2-iOs";
#ifdef DEBUG
	application = [application stringByAppendingString:@"-Debug"];
#endif
	
	NSString* device = [CIUniversal devicePlatformName];
	NSMutableDictionary* parameters = [@{@"name" : @"Messaging hub registration",
										 @"type" : @"0",
										 @"token" : token,
										 @"application" : application,
										 @"device" : device,
										 @"tags" : tags} mutableCopy];
	
	BOOL PUT = (uniqueId && secret);
	
	if(PUT)
	{
		URL = [URL URLByAppendingPathComponent:[NSString stringWithFormat:@"?id=%@", uniqueId]];
//		parameters[@"id"] = uniqueId;
		parameters[@"secret"] = secret;
		
		[[HTTPClient sharedHTTPClient] PUT:URL
								parameters:parameters
					   handleAuthorization:YES
									 start:NULL
									 retry:NULL
								   success:
		 ^(NSURLSessionDataTask * _Nonnull task, id _Nullable response)
		 {
//			 NSLog(@"\n\n\n\n\nPUSH NOTIFICATION IS PUT-REGISTERED: %@\n\n\n\n\n", parameters);
			 
			 completion(true, nil, nil);
		 }
								   failure:
		 ^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error)
		 {
			 completion(false, nil, error);
		 }];
	}
	else
	{
		[[HTTPClient sharedHTTPClient] POST:URL
								 parameters:parameters
						handleAuthorization:YES
									  start:NULL
									  retry:NULL
									success:
		 ^(NSURLSessionDataTask * _Nonnull task, id _Nullable response)
		 {
			 if([response isKindOfClass:[NSDictionary class]])
			 {
//				 NSLog(@"\n\n\n\n\nPUSH NOTIFICATION IS POST-REGISTERED: %@\n\n\n\n\n", parameters);
				 completion(true, (NSDictionary*)response, nil);
			 }
			 else
				 completion(false, nil, [NSError errorWithDomain:@"" code:0 userInfo:@{@"reason" : @"invalid response"}]);//TODO: errors system should be improved
		 }
									failure:
		 ^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error)
		 {
			 completion(false, nil, error);
		 }];
	}
}

@end
