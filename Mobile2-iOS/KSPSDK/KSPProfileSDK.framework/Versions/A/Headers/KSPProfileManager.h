//
//  KSPProfileManager.h
//  KSPSDK
//
//  Created by Di Chen on 9/24/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum
{
    KSPAuthenticationDurationTypeLongLived = 1,
    KSPAuthenticationDurationTypeShortLived = 2,
    KSPAuthenticationDurationTypeTemporary = 10
}KSPAuthenticationDurationType;;

typedef enum
{
    ProfileRequestTypeLogin,
    ProfileRequestTypeSignup,
    ProfileRequestTypeLogout,
    ProfileRequestTypeEditProfile,
    ProfileRequestTypeChangePassword,
    ProfileRequestTypeResetPassword,
    ProfileRequestTypeEditStatus,
}ProfileRequestType;

typedef enum
{
    UserPropertyNone,
    UserPropertyTypeBuildIn,
    UserPropertyTypeEnum,
    UserPropertyTypeText,
    UserPropertyTypeInt,
    UserPropertyTypeFloat,
    UserPropertyTypeDate
}UserPropertyType;

@protocol KSPProfileManagerDelegate;

@class KSPProperty, KSPUser, UserProperty;

@interface KSPProfileManager : NSObject

@property (nonatomic, readonly, assign) NSInteger minPasswordLength;
@property (nonatomic, readonly, assign) NSInteger maxPasswordLength;
@property (nonatomic, assign) BOOL authenticated;
@property (nonatomic, weak) id<KSPProfileManagerDelegate> delegate;
@property (nonatomic, retain) NSFetchedResultsController* propertiesFetchedResultsController;
@property (nonatomic, retain) NSFetchedResultsController* userPropertiesFetchedResultsController;
- (void) clearUsers;

- (void) loginWithUsername:(NSString*)username password:(NSString*)password completion:(void (^)(BOOL success, BOOL useTempPassword, KSPUser* user, NSError* error))completion;

- (void) logoutWithCompletion:(void (^)(BOOL success, NSError* error))completion;

- (void) signupUserWithUsername:(NSString *)username fullName:(NSString*)fullName email:(NSString*)email password:(NSString *)password confirmPassword:(NSString *)confirmPassword completion:(void (^)(BOOL success, KSPUser* user, NSError* error))completion;

- (void) updateUserWithUsername:(NSString*)username fullName:(NSString*)fullName email:(NSString*)email completion:(void (^)(BOOL success, NSError* error))completion;

- (void) updateUserWithStatus:(NSString*)status completion:(void (^)(BOOL success, NSError* error))completion;

- (void) changePasswordWithNewPassword:(NSString*)newPassword oldPassword:(NSString*)oldPassword completion:(void (^)(BOOL success, NSError* error))completion;

- (void) resetPasswordWithPassword:(NSString*)password completion:(void (^)(BOOL success, NSError* error))completion;

- (void) sendForgotPasswordEmailWithUsername:(NSString*)username completion:(void (^)(BOOL success, NSError* error))completion;

- (NSData*) getUserProfileImage;

- (void) updateUserProfileImageWithData:(NSData*)data completion:(void (^)(BOOL success, NSError* error))completion;

- (KSPUser*) getProfile;

- (void) synchronize;

- (UserProperty*) getUserPropertyByPropertyUid:(NSString*)propertyUid;

- (void) updateUserPropertyWithPropertyUid:(NSString*)propertyUid value:(NSString*)value completion:(void (^)(BOOL success, NSError* error))completion;

- (void) getUserCustomPropertiesWithCompletion:(void (^)(BOOL success, NSError* error))completion;

@end

@protocol KSPProfileManagerDelegate<NSObject>

@optional
- (void) profileManager:(KSPProfileManager*) manager requestStartingWithRequestType:(ProfileRequestType) RequestType;

- (void) profileManager:(KSPProfileManager*) manager requestFinishedWithRequestType:(ProfileRequestType) RequestType;

- (void) profileManager:(KSPProfileManager*) manager unauthorizedWithUserInfo:(NSDictionary*)userInfo;

@end