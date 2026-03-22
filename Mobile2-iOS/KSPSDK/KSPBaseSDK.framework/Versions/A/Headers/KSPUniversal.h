//
//  Universal.h
//  KSPSDK
//
//  Created by Di Chen on 9/6/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#define DEVICETYPE_WEB @"Web"
#define DEVICETYPE_IPHONE @"iPhone"
#define DEVICETYPE_IPAD @"iPad"
#define DEVICETYPE_ANDROIDPHONE @"AndroidPhone"
#define DEVICETYPE_ANDROIDTABLET @"AndroidTablet"
#define DEVICETYPE_WINDOWSPHONE @"WindowsPhone"

@interface KSPUniversal : NSObject
+ (DeviceType)deviceType;
+ (DeviceType) getDeviceType:(NSString *)deviceTypeStr;
+ (NSString *) getDeviceTypeStr:(DeviceType)deviceType;

+ (NSString*) appVersion;
+ (NSString*) build;
+ (NSString*) versionBuild;
+ (NSString*) longVersionBuild;
+ (NSString*) shortVersionBuild;

+ (void) setUserAuthWithUserUid:(NSString*)userUid authId:(NSString*)authId;
+ (void) clearUserAuth;
+ (NSString*) userAuth;
+ (NSString*) authorizedUserUid;
+ (NSString*) authorizedId;
+ (BOOL) getLoggedInUsingTempPassword;
+ (void) setLoggedInUsingTempPassword:(BOOL)loggedInUsingTempPassword;

+ (NSString*) deviceUid;
+ (NSString*) deviceToken;
@end

@interface NSDate(SDKHelpers)

+ (NSDate *) dateFromString:(NSString *)inputString;

+ (NSDateFormatter*) utcDateFormatter;
+ (NSDateFormatter*) localDateFormatter;
+ (NSString *) stringFromDate:(NSDate *)inputDate;
+ (NSString *) stringFromDate:(NSDate *)inputDate dateFormatter:(NSDateFormatter*)formatter;
+ (NSString*) getMMYYYY:(NSString*)mmYY;
+ (NSString*) flexibleDateStringFromDate:(NSDate *)date;
@end

@interface NSString(Boolean)
+ (NSString*) trueFalseStringFromBoolean:(BOOL) aBool;
@end