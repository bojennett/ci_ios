//
//  CIHubMessagingServices.h
//  CIAppliance
//
//  Created by Oren Leavitt on 6/4/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CIHubMessagingServices : NSObject

/**
 Registration
 */
+ (void) registerForHubNotificationsWithServerUrl:(NSURL*)serverUrl
									  deviceToken:(NSData*)deviceToken
									   completion:(void (^)(BOOL success, NSDictionary* response, NSError* error))completion;

/**
 Update
 */
+ (void) updateHubNotificationsWithServerUrl:(NSURL*)messagingHubUrl
									uniqueId:(NSString*)uniqueId
									  secret:(NSString*)secret
								 deviceToken:(NSData*)deviceToken
								  completion:(void(^)(BOOL success, NSDictionary* response, NSError *error))completion;

// Notification

//+(void) sendVideoCallNotificationWithServerUrl:(NSString*)serverUrl displayName:(NSString*)displayName meetingId:(NSString*)meetingId destUniversalId:(NSString*)destUniversalId completion:(void (^)(BOOL, id, NSError *))completion;

//+(void) sendVideoCallNotificationWithServerUrl:(NSString*)serverUrl displayName:(NSString*)displayName meetingId:(NSString*)meetingId targetIds:(NSArray*)targetIds completion:(void (^)(BOOL, id, NSError *))completion;

//+(void) sendVideoCallNotificationWithServerUrl:(NSString*)serverUrl displayName:(NSString*)displayName meetingId:(NSString*)meetingId targetProviders:(NSArray*)targetProviders targetNames:(NSArray*)targetNames completion:(void (^)(BOOL, id, NSError *))completion;

@end
