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

@class CIButton;

@interface CIUniversal : NSObject
//+ (DeviceType)deviceType;
//+ (DeviceType) getDeviceType:(NSString *)deviceTypeStr;
//+ (NSString *) getDeviceTypeStr:(DeviceType)deviceType;
//
+ (NSString*) appVersion;
+ (NSString*) longVersion;
+ (NSString*) shortVersion;

+ (NSString*)devicePlatformName;

//
//+ (void) setUserAuthWithUserUid:(NSString*)userUid authId:(NSString*)authId;
//+ (void) clearUserAuth;
//+ (NSString*) userAuth;
//+ (NSString*) authorizedUserUid;
//+ (NSString*) authorizedId;
//+ (BOOL) getLoggedInUsingTempPassword;
//+ (void) setLoggedInUsingTempPassword:(BOOL)loggedInUsingTempPassword;
//
//+ (NSString*) deviceUid;
//+ (NSString*) deviceToken;

+ (NSString *)urlDecodeSymbolConvert:(NSString *)input;
+ (NSURL *)buildContentUrl:(NSString*)sourceMediaFilePath assetRootPath:(NSString*)assetRootPath;
+ (NSURL *)buildContentUrl:(NSString*)sourceMediaFilePath assetRootPath:(NSString*)assetRootPath withExt:(NSString*)ext;

@end

@interface NSDate(SDKHelpers1)

+ (NSDate *) dateFromString:(NSString *)inputString;

// TODO:
+ (NSDate *) dateFromString1:(NSString *)inputString;

+ (NSDateFormatter*) utcDateFormatter;
+ (NSDateFormatter*) localDateFormatter;
+ (NSString *) stringFromDate:(NSDate *)inputDate;
+ (NSString *) stringFromDate1:(NSDate *)inputDate;
+ (NSString *) stringFromDate:(NSDate *)inputDate dateFormatter:(NSDateFormatter*)formatter;
+ (NSString*) getMMYYYY:(NSString*)mmYY;
+ (NSString*) flexibleDateStringFromDate:(NSDate *)date;

+ (BOOL) isToday:(NSDate*)date;
+ (BOOL) isHourOnly:(NSDate*)date;
+ (NSString*) shortTimeStringFromDate:(NSDate*)date;
+ (double) localUtcOffset;
+ (NSString*) localUtcOffsetHMS;

@end

//@interface NSString(Boolean)
//+ (NSString*) trueFalseStringFromBoolean:(BOOL) aBool;
//@end

@interface NSNumber(NSString)
+ (NSNumber*) numberFromString:(NSString*)string;
@end

@interface UITextField(Selection)
- (NSRange) selectedRange;
@end