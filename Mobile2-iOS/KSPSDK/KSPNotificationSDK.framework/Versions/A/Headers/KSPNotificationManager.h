//
//  KSPNotificationManager.h
//  KSPSDK
//
//  Created by Di Chen on 9/6/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import "KSPNotification.h"

typedef enum
{
    KSPNotificationTypeNone,
    KSPNotificationTypeRich = 1,
    KSPNotificationTypeSimple = 1 << 1
}KSPNotificationType;

@protocol KSPNotificationManagerDelegate;

@interface KSPNotificationManager : NSObject

@property (nonatomic, weak) id<KSPNotificationManagerDelegate> delegate;
@property (nonatomic, readonly) NSInteger unreadCount;
@property (nonatomic, weak) NSDate* lastSyncTime;

- (void) stopMonitorDeletingNotifications;
- (void) startMonitorDeletingNotifications;

- (void) clearNotifications;

- (void) getNotificationUpdatesWithType:(KSPNotificationType)type completion:(void (^)(BOOL success, NSError* error))completion;

- (void) getNotificationUpdatesWithOwnerUid:(NSString*)ownerUid type:(KSPNotificationType)type completion:(void (^)(BOOL success, NSError* error))completion;

- (void) getNotificationWithUid:(NSString *)uid completion:(void (^)(BOOL success, NSError* error))completion;

- (void) deleteNotificationWithUid:(NSString*)uid completion:(void (^)(BOOL success, NSError* error))completion;
- (void) readNotificationWithUid:(NSString*)uid fromPushNotification:(BOOL)fromPushNotification  completion:(void (^)(BOOL success, NSError* error))completion;

- (NSFetchedResultsController *) createNotificationFetchedResultsControllerWithOwnerUid:(NSString*)ownerUid;

- (NSString *) getNotificationContentWithUid:(NSString*)uid error:(NSError**)error;
@end

@protocol KSPNotificationManagerDelegate

@optional
- (void) notificationManagerNotificationsChanged;
- (void) notificationManager:(KSPNotificationManager*)manager didReceiveNotification:(KSPNotification*)notification forState:(UIApplicationState)state;

@end