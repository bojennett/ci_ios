//
//  CISettings.h
//  CIAppliance
//
//  Created by Oren Leavitt on 6/9/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@class CIConnectionInfo;

// Dashboard option switches
#define SETTINGS_SHOW_UPCOMING_SESSIONS(flags)      (((flags) & CIDashboardFlagsShowUpcomingSessions) != 0)
#define SETTINGS_SHOW_MEASUREMENTS(flags)           (((flags) & CIDashboardFlagsShowMeasurements) != 0)
#define SETTINGS_SHOW_LIBRARY(flags)                (((flags) & CIDashboardFlagsShowLibrary) != 0)
#define SETTINGS_SHOW_SESSION_START_TIME(flags)     (((flags) & CIDashboardFlagsShowSessionStartTime) != 0)

// Notification option switches
#define SETTINGS_START_REMINDER(flags)              (((flags) & CINotificationFlagsStartReminder) != 0)
#define SETTINGS_COMPLETION_REMINDER(flags)         (((flags) & CINotificationFlagsCompletionReminder) != 0)
#define SETTINGS_SILENT_PERIOD(flags)               (((flags) & CINotificationFlagsSilentPeriod) != 0)


typedef NS_ENUM(NSInteger, CIBloodGlucoseApplication)
{
	CIBloodGlucoseApplicationGlooko = 0,
	CIBloodGlucoseApplicationiHealth
};


@interface CISettings : NSObject

// Initialization and defaults

+ (void) initSettings;


// Activation configuration

+ (NSString* _Nullable)contentBaseUrl;
+ (void) setContentBaseUrl:(NSString* _Nullable)url;

+ (NSURL* _Nullable)hubMessagingUrl;
+ (void) setHubMessagingUrl:(NSURL* _Nullable)url;

+ (NSString* _Nullable)hubMessagingId;
+ (void) setHubMessagingId:(NSString* _Nullable)id;

+ (NSString* _Nullable)hubMessagingSecret;
+ (void) setHubMessagingSecret:(NSString* _Nullable)secret;

+ (NSString* _Nullable)iHealthEmail;
+ (void) setIhealthEmail:(NSString* _Nullable)email;

+ (BOOL)patientPinRequired;
+ (void) setPatientPinRequired:(BOOL)pinRequired;

+ (NSString* _Nullable)patientPin;
+ (void) setPatientPin:(NSString* _Nullable)pin;

//+ (id) activationDate;
//+ (void) setActivationDate:(id)date;

// Vitals configuration

+ (CIVitalOptionsType) getVitalOptions:(CIMeasurementType)vitalMeasurementType;
+ (void) setVitalOptions:(CIMeasurementType)vitalMeasurementType options:(CIVitalOptionsType)options;

+ (CIBloodGlucoseApplication) bloodGlucoseApplication;
+ (void) setBloodGlucoseApplication:(CIBloodGlucoseApplication)bloodGlucoseApplication;

+ (NSString* _Nullable) latestGlookoMeasurement;
+ (void) setLatestGlookoMeasurement:(NSString* _Nonnull)measurementUUID;

// Dashboard configuration

+ (int)dashboardFlags;
+ (void) setDashboardFlags:(int)flags;

+ (NSString* _Nullable)libraryUrl;
+ (void) setLibraryUrl:(NSString* _Nullable)url;

+ (NSString* _Nullable)configLibraryUrl;
+ (NSString* _Nullable)configLibraryUrlNoDefault;
+ (void) setConfigLibraryUrl:(NSString* _Nullable)url;

+ (NSString* _Nullable)libraryButtonTitle;
+ (NSString* _Nullable)libraryButtonTitleNoDefault;
+ (void) setLibraryButtonTitle:(NSString* _Nullable)title;

+ (NSString* _Nonnull)libraryName;

+ (NSString* _Nonnull)sessionName;
+ (NSString* _Nullable)sessionNameNoDefault;
+ (void) setSessionName:(NSString* _Nullable)name;

+ (NSString* _Nullable)answerDelimiter;
+ (void) setAnswerDelimiter:(NSString* _Nullable)delimiter;


// Notification configuration

+ (int)notificationFlags;
+ (void) setNotificationFlags:(int)flags;

+ (NSString* _Nullable)startReminderInterval;
+ (void) setStartReminderInterval:(NSString* _Nullable)value;

+ (NSString* _Nullable)completionReminderInterval;
+ (void) setCompletionReminderInterval:(NSString* _Nullable)value;

+ (id _Nullable)silentPeriodStart;
+ (void) setSilentPeriodStart:(id _Nullable)date;

+ (id _Nullable)silentPeriodEnd;
+ (void) setSilentPeriodEnd:(id _Nullable)date;

+ (NSString* _Nullable) getCustomerNumber:(CIConnectionInfo* _Nonnull)info;
+ (void) setCustomerNumber:(NSString* _Nullable)value;

+ (BOOL) isSilentPeriodNow;
+ (BOOL) isSilentPeriod:(NSDate* _Nonnull)date;

+ (NSDate* _Nullable) silentPeriodStartToday;
+ (NSDate* _Nullable) silentPeriodEndToday;

// Incomimg calls

+ (id _Nullable) callWaitingTime;
+ (void) setCallWaitingTime:(id _Nullable)datetime;

+ (NSString* _Nullable) callWaitingMeetingID;
+ (void) setCallWaitingMeetingID:(NSString* _Nullable)value;

// Session completion

+ (NSString* _Nullable) lastSessionMeasurementUid;
+ (void) setLastSessionMeasurementUid:(NSString* _Nullable)value;

// Misc

+ (int) HSMeasurementRetryCount;
+ (void) setHSMeasurementRetryCount:(int)count;

+ (BOOL) HSExternalMeasurement;
+ (void) setHSExternalMeasurement:(BOOL)state;

@end
