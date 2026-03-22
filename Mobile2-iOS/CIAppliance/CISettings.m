//
//  CISettings.m
//  CIAppliance
//
//  Created by Oren Leavitt on 6/9/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import "CISettings.h"
#import "CIAppliance-Swift.h"
#import "KKKeychain.h"
#import "SSKeychain.h"
#import "CIPeripheralVendors.h"



@implementation CISettings

#pragma mark - Initialization and defaults

+ (void) initSettings
{
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    BOOL sync = NO;
    
    if(![defaults objectForKey:SETTING_PLAY_SOUND]){
        [defaults setObject:[NSNumber numberWithBool:NO] forKey:SETTING_PLAY_SOUND];
        sync = YES;
    }
    
    if(![defaults objectForKey:KEY_HUB_MESSAGING_URL]){
        [defaults setObject:DEFAULT_MESSAGING_HUB_URL forKey:KEY_HUB_MESSAGING_URL];
        sync = YES;
    }
    
    NSString* libraryURL = [defaults objectForKey:KEY_LIBRARY_URL];
    if(!libraryURL)
    {       // if no value is set, set to the default
        [defaults setObject:DEFAULT_LIBRARY_URL_NEW forKey:KEY_LIBRARY_URL];
        sync = YES;
    } else {      // if a value is set, check to see if it is an old URL that requires conversion
        if ([libraryURL isEqualToString:DEFAULT_LIBRARY_URL_ORIGINAL]) {
            [defaults setObject:DEFAULT_LIBRARY_URL_NEW forKey:KEY_LIBRARY_URL];
            sync = YES;
        }
    }
    
    if(![defaults objectForKey:KEY_CONTENT_BASE_URL]){
        [defaults setObject:DEFAULT_CONTENT_BASE_URL forKey:KEY_CONTENT_BASE_URL];
        sync = YES;
    }
    
    // Initialize defaults if they have not been set already.
    NSNumber* n = [defaults objectForKey:KEY_VITAL_WEIGHT];
    if (n == nil) {
        [self setDefaultMeasurementOptions];
    }
    
    // Initialize Measurement type defaults if they have not been set already.
    if([defaults objectForKey:BP_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:IHEALTH_VENDOR forKey:BP_MEASUREMENT];
        sync = YES;
    }
    if([defaults objectForKey:WEIGHT_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:IHEALTH_VENDOR forKey:WEIGHT_MEASUREMENT];
        sync = YES;
    }
    if([defaults objectForKey:PULSEOX_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:IHEALTH_VENDOR forKey:PULSEOX_MEASUREMENT];
        sync = YES;
    }
    if([defaults objectForKey:SPIRO_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:MIR_VENDOR forKey:SPIRO_MEASUREMENT];
        sync = YES;
    }
    if([defaults objectForKey:TEMPERATURE_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:IHEALTH_VENDOR forKey:TEMPERATURE_MEASUREMENT];
        sync = YES;
    }
    if([defaults objectForKey:BG_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:GLOOKO_VENDOR forKey:BG_MEASUREMENT];
        sync = YES;
    }
    if([defaults objectForKey:PEDOMETER_MEASUREMENT] == nil)
    {       // if no value is set, set to the default
        [defaults setObject:IHEALTH_VENDOR forKey:PEDOMETER_MEASUREMENT];
        sync = YES;
    }

    if (sync) {
        [defaults synchronize];
    }
}

+ (void) setDefaultMeasurementOptions
{
	/*
	 Defaults are all-reset
	 */
	[self setVitalOptions:CIMeasurementTypeWeight options:CIVitalOptionsNone];
	[self setVitalOptions:CIMeasurementTypeBloodPressure options:CIVitalOptionsNone];
	[self setVitalOptions:CIMeasurementTypeBloodSugar options:CIVitalOptionsNone];
	[self setVitalOptions:CIMeasurementTypeOxygen options:CIVitalOptionsNone];
	[self setVitalOptions:CIMeasurementTypeTemperature options:CIVitalOptionsNone];
	[self setVitalOptions:CIMeasurementTypePeakFlow options:CIVitalOptionsNone];
	[self setVitalOptions:CIMeasurementTypePedometer options:CIVitalOptionsNone];
}

#pragma mark - Activation configuration

+ (NSURL*) hubMessagingUrl
{
	NSString* urlString = [self objectForKey:KEY_HUB_MESSAGING_URL];
	return [NSURL URLWithString:urlString];
}

+ (void) setHubMessagingUrl:(NSURL*)url
{
    [self setObject:url.absoluteString forKey:KEY_HUB_MESSAGING_URL];
}

+ (NSString*)hubMessagingId
{
    return [self objectForKey:KEY_HUB_MESSAGING_ID];
}

+ (void) setHubMessagingId:(NSString*)id
{
    [self setObject:id forKey:KEY_HUB_MESSAGING_ID];
}

+ (NSString*)hubMessagingSecret
{
    return [self objectForKey:KEY_HUB_MESSAGING_SECRET];
}

+ (void) setHubMessagingSecret:(NSString*)secret
{
    [self setObject:secret forKey:KEY_HUB_MESSAGING_SECRET];
}

+ (NSString*)iHealthEmail
{
    return [self objectForKey:KEY_IHEALTH_EMAIL];
}

+ (void) setIhealthEmail:(NSString *)email
{
    [self setObject:email forKey:KEY_IHEALTH_EMAIL];
}

+ (BOOL)patientPinRequired
{
    NSString *value = [self objectForKey:KEY_PATIENT_PIN_REQUIRED];
    return [value isEqualToString:@"Yes"];
}

+ (void) setPatientPinRequired:(BOOL)pinRequired
{
    [self setObject:pinRequired ? @"Yes" : @"No" forKey:KEY_PATIENT_PIN_REQUIRED];
}

+ (NSString*)patientPin
{
    return [self objectForKey:KEY_PATIENT_PIN];
}

+ (void) setPatientPin:(NSString *)pin
{
    [self setObject:pin forKey:KEY_PATIENT_PIN];
}

//+ (id) activationDate
//{
//    return [self objectForKey:KEY_ACTIVATION_DATE];
//}
//
//+ (void) setActivationDate:(id)date
//{
//    [self setObject:date forKey:KEY_ACTIVATION_DATE];
//}


#pragma mark - Dashboard configuration

+ (int)dashboardFlags
{
    return [self intValueForKey:KEY_DASHBOARD_FLAGS orDefault:
            CIDashboardFlagsShowUpcomingSessions |
            CIDashboardFlagsShowMeasurements |
            CIDashboardFlagsShowLibrary |
            CIDashboardFlagsShowSessionStartTime];
}

+ (void) setDashboardFlags:(int)flags
{
    NSString *value = [NSString stringWithFormat:@"%d", flags];
    [self setObject:value forKey:KEY_DASHBOARD_FLAGS];
}

+ (NSString*)libraryUrl
{
    return [self objectForKey:KEY_LIBRARY_URL];
}

+ (void) setLibraryUrl:(NSString*)url
{
    [self setObject:url forKey:KEY_LIBRARY_URL];
}

+ (NSString*)configLibraryUrl
{
    NSString *value = [self objectForKey:KEY_CONFIG_LIBRARY_URL];
    if (value && value.length > 0) {
        // Return the one set in config screen
        return value;
    }
    
    // Return the one set in sync
    return [self libraryUrl];
}

+ (NSString*)configLibraryUrlNoDefault
{
    return [self objectForKey:KEY_CONFIG_LIBRARY_URL];
}

+ (void) setConfigLibraryUrl:(NSString*)url
{
    url = [url stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    [self setObject:url forKey:KEY_CONFIG_LIBRARY_URL];
}

+ (NSString*)libraryButtonTitle
{
    NSString *value = [self objectForKey:KEY_LIBRARY_BUTTON_TITLE];
    if (value && value.length > 0) {
        // Return the value set in config screen
        
        return [NSString stringWithFormat:LIBRARY_BUTTON_TITLE_FMT,value];
    }
    
    // Return the default value
    return [NSString stringWithFormat:NSLocalizedString(@"Browse the %@", nil), NSLocalizedString(@"Library >", nil)];
}
+ (NSString*)libraryButtonTitleNoDefault
{
    return [self objectForKey:KEY_LIBRARY_BUTTON_TITLE];
}

+ (void) setLibraryButtonTitle:(NSString*)title
{
    title = [title stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    [self setObject:title forKey:KEY_LIBRARY_BUTTON_TITLE];
}

+ (NSString*)libraryName
{
    NSString *value = [self objectForKey:KEY_LIBRARY_BUTTON_TITLE];
    if (value && value.length > 0) {
        // Return the value set in config screen
        return value;
    }
    
    // Return the default value
    return DEFAULT_LIBRARY_BUTTON_TITLE;
}

+ (NSString*)sessionName
{
    NSString *value = [self objectForKey:KEY_SESSION_NAME];
    if (value && value.length > 0) {
        // Return the value set in config screen
        return value;
    }
    
    // Return the default value
    return DEFAULT_SESSION_NAME;
}

+ (NSString*)sessionNameNoDefault
{
    return [self objectForKey:KEY_SESSION_NAME];
}

+ (void) setSessionName:(NSString*)name
{
    name = [name stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    [self setObject:name forKey:KEY_SESSION_NAME];
}

+ (NSString*)answerDelimiter
{
    return [self objectForKey:KEY_ANSWER_DELIMITER];
}

+ (void) setAnswerDelimiter:(NSString*)delimiter
{
    [self setObject:delimiter forKey:KEY_ANSWER_DELIMITER];
}

+ (NSString*)contentBaseUrl
{
    return [self objectForKey:KEY_CONTENT_BASE_URL];
}

+ (void) setContentBaseUrl:(NSString*)url
{
    [self setObject:url forKey:KEY_CONTENT_BASE_URL];
}



#pragma mark - Vitals configuration

+ (CIVitalOptionsType) getVitalOptions:(CIMeasurementType)vitalMeasurementType
{
    CIVitalOptionsType defaultOptions = CIVitalOptionsNone;
    NSNumber* n = nil;
    
    switch (vitalMeasurementType) {
            
        case CIMeasurementTypeWeight:
            n = [self objectForKey:KEY_VITAL_WEIGHT];
            defaultOptions = CIVitalOptionsBoth;
            break;
            
        case CIMeasurementTypeBloodPressure:
            n = [self objectForKey:KEY_VITAL_BLOODPRESSURE];
            defaultOptions = CIVitalOptionsBoth;
            break;
            
        case CIMeasurementTypeBloodSugar:
            n = [self objectForKey:KEY_VITAL_GLUCOSE];
            defaultOptions = CIVitalOptionsManual;
            break;
            
        case CIMeasurementTypeOxygen:
            n = [self objectForKey:KEY_VITAL_OXYGEN];
            defaultOptions = CIVitalOptionsBoth;
            break;
            
        case CIMeasurementTypeTemperature:
            n = [self objectForKey:KEY_VITAL_TEMPERATURE];
            defaultOptions = CIVitalOptionsNone;
            break;
            
        case CIMeasurementTypePeakFlow:
            n = [self objectForKey:KEY_VITAL_PEAKFLOW];
            defaultOptions = CIVitalOptionsNone;
            break;
        case CIMeasurementTypePedometer:
            n = [self objectForKey:KEY_VITAL_PEDOMETER];
            defaultOptions = CIVitalOptionsNone;
            break;
            
        default:
            break;
    }
    
    return (n) ? n.integerValue : defaultOptions;
}

+ (void) setVitalOptions:(CIMeasurementType)vitalMeasurementType options:(CIVitalOptionsType)options
{
    NSString* key = nil;
    
    switch (vitalMeasurementType) {
            
        case CIMeasurementTypeWeight:
            key = KEY_VITAL_WEIGHT;
            break;
            
        case CIMeasurementTypeBloodPressure:
            key = KEY_VITAL_BLOODPRESSURE;
            break;
            
        case CIMeasurementTypeBloodSugar:
            key = KEY_VITAL_GLUCOSE;
            break;
            
        case CIMeasurementTypeOxygen:
            key = KEY_VITAL_OXYGEN;
            break;
            
        case CIMeasurementTypeTemperature:
            key = KEY_VITAL_TEMPERATURE;
            break;
            
        case CIMeasurementTypePeakFlow:
            key = KEY_VITAL_PEAKFLOW;
            break;
            
        case CIMeasurementTypePedometer:
            key = KEY_VITAL_PEDOMETER;
            break;
            
        default:
            break;
    }
    
    if (key) {
        [self setObject:[NSNumber numberWithInt:options] forKey:key];
    }
}

+ (CIBloodGlucoseApplication) bloodGlucoseApplication
{
	CIBloodGlucoseApplication bloodGlucoseApplication;

	NSNumber* application = [self objectForKey:KEY_BLOOD_GLOOCOSE_APPLICATION];
	if(application)
		bloodGlucoseApplication = (CIBloodGlucoseApplication)application.integerValue;
	else
		bloodGlucoseApplication = CIBloodGlucoseApplicationGlooko;
	
	return bloodGlucoseApplication;
}

+ (void) setBloodGlucoseApplication:(CIBloodGlucoseApplication)bloodGlucoseApplication
{
	[self setObject:@(bloodGlucoseApplication) forKey:KEY_BLOOD_GLOOCOSE_APPLICATION];
}

+ (NSString* _Nullable) latestGlookoMeasurement
{
	return [self objectForKey:KEY_LATEST_GLOOKO_MEASUREMENT];
}
+ (void) setLatestGlookoMeasurement:(NSString* _Nonnull)measurementUUID
{
	[self setObject:measurementUUID forKey:KEY_LATEST_GLOOKO_MEASUREMENT];
}

#pragma mark - Notification configuration

+ (int)notificationFlags
{
    return [self intValueForKey:KEY_NOTIFICATION_FLAGS orDefault:
            CINotificationFlagsNone];
}

+ (void) setNotificationFlags:(int)flags
{
    NSString *value = [NSString stringWithFormat:@"%d", flags];
    [self setObject:value forKey:KEY_NOTIFICATION_FLAGS];
}

+ (NSString*)startReminderInterval
{
    return [self objectForKey:KEY_START_REMINDER_INTERVAL];
}

+ (void) setStartReminderInterval:(NSString*)value
{
    [self setObject:value forKey:KEY_START_REMINDER_INTERVAL];
}

+ (NSString*)completionReminderInterval;
{
    return [self objectForKey:KEY_COMPLETION_REMINDER_INTERVAL];
}

+ (void) setCompletionReminderInterval:(NSString*)value
{
    [self setObject:value forKey:KEY_COMPLETION_REMINDER_INTERVAL];
}

+ (id)silentPeriodStart;
{
    return [self objectForKey:KEY_SILENT_PERIOD_START];
}

+ (void) setSilentPeriodStart:(id)date
{
    [self setObject:date forKey:KEY_SILENT_PERIOD_START];
}

+ (id)silentPeriodEnd
{
    return [self objectForKey:KEY_SILENT_PERIOD_END];
}

+ (void) setSilentPeriodEnd:(id)date
{
    [self setObject:date forKey:KEY_SILENT_PERIOD_END];
}

// Checks to see if current time now is within silent period if enabled.
+ (BOOL) isSilentPeriodNow
{
    return [self isSilentPeriod:[NSDate date]];
}

// Checks to see if specified time is within silent period if enabled.
+ (BOOL) isSilentPeriod:(NSDate*)date
{
    BOOL silent = NO;
    int notificationFlags = [self notificationFlags];
    
    // Is silent period option enabled?
    if ((notificationFlags & CINotificationFlagsSilentPeriod) != 0) {

        unsigned int flags = NSCalendarUnitHour | NSCalendarUnitMinute;
        NSCalendar* calendar = [NSCalendar currentCalendar];
        
        NSDateComponents* startTimeComponents = [calendar components:flags fromDate:[CISettings silentPeriodStart]];
        NSDateComponents* endTimeComponents = [calendar components:flags fromDate:[CISettings silentPeriodEnd]];
        NSDateComponents* timeComponents = [calendar components:flags fromDate:date];
        int startTimeMinutes = startTimeComponents.hour * 60 + startTimeComponents.minute;
        int endTimeMinutes = endTimeComponents.hour * 60 + endTimeComponents.minute;
        int timeMinutes = timeComponents.hour * 60 + timeComponents.minute;
        
        DLog(@"Start time: %d  Compare time: %d   End time: %d", startTimeMinutes, timeMinutes, endTimeMinutes);
        if (startTimeMinutes < endTimeMinutes) {
            // Start and end time are the same day.
            silent = (timeMinutes >= startTimeMinutes && timeMinutes < endTimeMinutes);
        }
        else {
            // End time is in next day.
            silent = (timeMinutes >= startTimeMinutes || timeMinutes < endTimeMinutes);
        }
    }
    
    return silent;
}

+ (NSDate*) silentPeriodStartToday
{
    NSDate* now = [NSDate date];
    unsigned int flags = NSCalendarUnitHour | NSCalendarUnitMinute;
    NSCalendar* calendar = [NSCalendar currentCalendar];
    
    NSDateComponents* startTimeComponents = [calendar components:flags fromDate:[CISettings silentPeriodStart]];
    NSDateComponents* compNow = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:now];
    
    startTimeComponents.day = compNow.day;
    startTimeComponents.month = compNow.month;
    startTimeComponents.year = compNow.year;

    NSDate* startDateToday = [calendar dateFromComponents:startTimeComponents];
    DLog(@"%@", startDateToday);
    return startDateToday;
}

+ (NSDate*) silentPeriodEndToday
{
    NSDate* now = [NSDate date];
    unsigned int flags = NSCalendarUnitHour | NSCalendarUnitMinute;
    NSCalendar* calendar = [NSCalendar currentCalendar];
    
    NSDateComponents* startTimeComponents = [calendar components:flags fromDate:[CISettings silentPeriodStart]];
    NSDateComponents* endTimeComponents = [calendar components:flags fromDate:[CISettings silentPeriodEnd]];
    NSDateComponents* compNow = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:now];
    
    endTimeComponents.day = compNow.day;
    endTimeComponents.month = compNow.month;
    endTimeComponents.year = compNow.year;
    
    // For the end date, we need to see if it is in the next day...
    int startTimeMinutes = startTimeComponents.hour * 60 + startTimeComponents.minute;
    int endTimeMinutes = endTimeComponents.hour * 60 + endTimeComponents.minute;
    
    NSDate* endDateToday = [calendar dateFromComponents:endTimeComponents];
    if (endTimeMinutes < startTimeMinutes) {
        // End time is in next day. Add one day
        NSDateComponents *compOneDay = [[NSDateComponents alloc] init];
        compOneDay.day = 1;
        endDateToday = [calendar dateByAddingComponents:compOneDay toDate:endDateToday options:0];
    }
    
    DLog(@"%@", endDateToday);
    return endDateToday;
}

+ (NSString*) getCustomerNumber:(CIConnectionInfo*)info
{
    //New code added to set the passcode as customerId for settings screen and old code commented above
    NSError *error = nil;
    NSString *customerId = [SSKeychain passwordForService:[NSBundle mainBundle].bundleIdentifier account:@"customerId" error:&error];
    
    [self setCustomerNumber:customerId];
    DLog(@"Customer number: %@", customerId);
    return customerId;
}

+ (void) setCustomerNumber:(NSString*)value
{
    [self setObject:value forKey:KEY_CUSTOMER_NUMBER];
}


#pragma mark - Incomimg calls

+ (id) callWaitingTime
{
    return [self objectForKey:KEY_CALL_WAITING_TIME];
}

+ (void) setCallWaitingTime:(id)datetime
{
    [self setObject:datetime forKey:KEY_CALL_WAITING_TIME];
}

+ (NSString*) callWaitingMeetingID
{
    return [self objectForKey:KEY_CALL_WAITING_MEETINGID];
}

+ (void) setCallWaitingMeetingID:(NSString*)value
{
    [self setObject:value forKey:KEY_CALL_WAITING_MEETINGID];
}


#pragma mark - Session completion

+ (NSString*) lastSessionMeasurementUid
{
    return [self objectForKey:KEY_LAST_SESSION_MEASUREMENT_UID];
}

+ (void) setLastSessionMeasurementUid:(NSString*)value
{
    [self setObject:value forKey:KEY_LAST_SESSION_MEASUREMENT_UID];
}

#pragma mark - Misc

+ (int) HSMeasurementRetryCount
{
    return [self intValueForKey:KEY_HS_MEASUREMENT_RETRY_COUNT orDefault: 0];
}

+ (void) setHSMeasurementRetryCount:(int)count
{
    NSString *value = [NSString stringWithFormat:@"%d", count];
    [self setObject:value forKey:KEY_HS_MEASUREMENT_RETRY_COUNT];
}

+ (BOOL) HSExternalMeasurement
{
    NSString *value = [self objectForKey:KEY_IS_HS_READING_MEASUREMENT];
    return [value isEqualToString:@"Yes"];
}

+ (void) setHSExternalMeasurement:(BOOL)state
{
    [self setObject:state ? @"Yes" : @"No" forKey:KEY_IS_HS_READING_MEASUREMENT];
}

#pragma mark - Helper functions

+ (int)intValueForKey:(NSString*)key orDefault:(int)defaultValue
{
    NSString *value = [self objectForKey:key];
    if (value.length > 0) {
        return [value intValue];
    }
    
    return defaultValue;
}

+ (id)objectForKey:(NSString *)defaultName
{
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:defaultName];
}

+ (void) setObject:(id)value forKey:(NSString *)defaultName
{
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:value forKey:defaultName];
    [defaults synchronize];
}

@end
