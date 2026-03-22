//
//  CIAppDelegate.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

@import AVFoundation;

#import "CIAppDelegate.h"

#ifndef DEBUG

#import <Fabric/Fabric.h>
#import <Crashlytics/Crashlytics.h>

#endif

#import "CIAppliance-Swift.h"

#import "CIActivationCodeViewController.h"
#import "CIHubMessagingServices.h"
#import "CISettings.h"


#define kZoomSDKAppKey      @"7KnSWh1bU8FpHlaNqa3j4tfoTuLMJAI0J8Zi"//client key
#define kZoomSDKAppSecret   @"p8WwvMjXW4BrrbuD8Z0tLfquhGAiMbBymlvQ"//client secret
#define kZoomSDKDomain      @"api.zoom.us" //zoom domain, such as "zoom.us"

//#define PNS_API_ENDPOINT @"https://services.cihealthharmony.com/"
//#define PNS_API_KEY @"5xg8wvaaxga6-aaaczx8"
//#define PNS_API_CLIENT_SECRET @"c9d0b3xg58c8xg2c9faa"

// Unique identifier key generated when a dashboard is setup to monitor this app on Flurry (www.Flurry.com)
// Dashboard login:
// Oren@odysseyinc.com
// cihh2014
// Create an official dashboard once we're in production
#define kFlurryAppIdKey     @"DXCZBQDKQBPXDZ8PBXZV"


@interface CIAppDelegate (RemoteNotifications)

- (void) registerForPushNotifications;

@end


@interface CIAppDelegate (PasscodesInternal) <KKPasscodeViewControllerDelegate>

- (BOOL) isPasscodeRequired;
- (BOOL) checkAndShowPasscodeRequired;
- (BOOL) checkAndShowPasscodeRequired:(BOOL)isLaunchingVideoCall;

@end


@interface CIAppDelegate() <ZoomSDKAuthDelegate, ZoomSDKMeetingServiceDelegate, UIAlertViewDelegate>

@property (strong, nonatomic) CIPasscodeEnteredCompletionBlock passcodeCompletion;

@end


@implementation CIAppDelegate
{
    BOOL _submittingAnswers;
    BOOL _healthSessionIsSubmittingAnswers;
    NSString* _meetingID;
    UIAlertView* _alertIncomingCall;
    UIAlertView* _alertMessage;
    NSTimer* _guidedAccessRetryTimer;
    int _guidedAccessRetryCount;
    NSTimer* _videoCallRetryTimer;
    int _videoCallRetryCount;
    BOOL _videoCallPending;
    NSString* _videoCallMessage;
    NSTimer* _pendingVideoCallCheckTimer;
    BOOL _isPasscodeScreenActive;
    BOOL _isShowMainViewWithPasscodeCheck;
    BOOL _isAppStartup;
    CILoginActionType _loginAction;
    int _lastMeetingReturnError;
    UINavigationController* _passcodeNavController;
    UINavigationController* _homeNavController;
    KKPasscodeViewController* _passcodeViewController;
    BOOL _zoomInitialized;
}

#pragma mark - General Helpers

+ (CIAppDelegate*)sharedDelegate
{
    return (CIAppDelegate*)[[UIApplication sharedApplication] delegate];
}

#pragma mark - Begin Launching

- (BOOL) application:(UIApplication*)application willFinishLaunchingWithOptions:(nullable NSDictionary*)launchOptions//this method is called before the State Restoration process. Hence, anything that is needed during the process must be initialized here
{
//	[[[Keychain alloc] init] cleanup];
#ifndef DEBUG
	
	[Fabric with:@[[Crashlytics class]]];
	
#endif
	
	// Set a trap for unhandled exceptions
	[self setupCrashHandlers];
 	
	[MagicalRecord setupCoreDataStackWithAutoMigratingSqliteStoreNamed:@"NewDataModel"];
	[MagicalRecord setLoggingLevel:MagicalRecordLoggingLevelError];
    
     _applianceManager = [[CIApplianceManager alloc] init];
    
    [self migrateDatabasefromOlderVersion];
    
    [[CIHealthSessionManager sharedManager] setPatientDelegate:[CIHealthHarmonyPatientInfoDelegate sharedDelegate]];
	
	_isAppStartup = YES;
	_zoomInitialized = NO;
	// Assume good until reachability determines otherwise.
	_isConnectionAvailable = YES;
	_homeScreenHasAppeared = NO;
	_loginAction = CILoginActionNone;
	
	[[KKPasscodeLock sharedLock] setDefaultSettings];
	[KKPasscodeLock sharedLock].eraseOption = NO;
	[KKPasscodeLock sharedLock].attemptsAllowed = 10;
    //convert english to frech langauge ---- Om Bhagwan
	[KKPasscodeLock sharedLock].failedAttemptsMessage = NSLocalizedString(@"Device is locked. Please contact support to get your PIN.", nil);
	
	
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reachabilityChanged:) name:AFNetworkingReachabilityDidChangeNotification object:nil];
	
	[self customizeDefaultStyles];
	
	[CISettings initSettings];
	
	[[UIApplication sharedApplication] cancelAllLocalNotifications];
	
	/*
	 Root Controller initialization, etc
	 */
	if(self.applianceManager.isActivated)
		[self showMainView];
	else
	{
		// First, try restore from patient info saved on keychain?
		[_applianceManager cancelAllReminderNotifications];
		[[KKPasscodeLock sharedLock] setPasscode:@""];
		[[KKPasscodeLock sharedLock] reset];

		[self showActivationView];
	}
	
	return YES;
}

-(void)migrateDatabasefromOlderVersion
{
    NSError *apperror = nil;
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES);
    NSString *appSupportDirectory = paths.firstObject;
    NSString *totalAppDirectory = [appSupportDirectory stringByAppendingString:@"/CIAppliance/"];
    
    NSFileManager *filemanager = [NSFileManager defaultManager];
    NSArray<NSString *> *filearray =[filemanager contentsOfDirectoryAtPath:totalAppDirectory error:&apperror];
    
    for (NSString * files in filearray){
        NSLog(@"%@",files);
    }
    
    NSString *filename = [totalAppDirectory stringByAppendingString:@"DataModel"];
    if ([filemanager fileExistsAtPath:filename]) {
        NSLog(@"File exists");
    }
    
    sqlite3 *sqlite3database;
    
    BOOL openDatabaseResult = sqlite3_open([filename UTF8String], &sqlite3database);
    if(openDatabaseResult == SQLITE_OK)
    {
        NSMutableArray <CIMeasurement *> *arraymeasure = [[NSMutableArray alloc]init];
        NSMutableArray <CIMeasurementValue *> *arraymeasVal = [[NSMutableArray alloc]init];
        
        NSString *querySQL = [NSString stringWithFormat:
                              @"SELECT * from ZCIMeasurement"];
        const char *query_stmt = [querySQL UTF8String];
        sqlite3_stmt *statement;
        if (sqlite3_prepare_v2(sqlite3database,
                               query_stmt, -1, &statement, NULL) == SQLITE_OK)
        {
            
            while (sqlite3_step(statement) == SQLITE_ROW)
            {
                CIMeasurement *measurement = [[CIAppDelegate sharedDelegate].applianceManager addNew:ENTITY_MEASUREMENT withMOC:[NSManagedObjectContext MR_defaultContext]];
                
                measurement.manualEntry = [NSNumber numberWithInt:sqlite3_column_int(statement, 3)];
                measurement.pendingPost = [NSNumber numberWithInt:sqlite3_column_int(statement, 4)];
                measurement.processingType = [NSNumber numberWithInt:sqlite3_column_int(statement, 5)];
                measurement.type = [NSNumber numberWithInt:sqlite3_column_int(statement, 6)];
                /*
                    Calculate the captured date for measurement
                 */
                NSString *dateString = [[NSString alloc] initWithUTF8String:(const char *) sqlite3_column_text(statement, 8)];
                NSNumber *dateinDouble = [NSNumber numberFromString:dateString];
                NSNumber *time = [NSNumber numberWithDouble:([dateinDouble doubleValue])];
                NSTimeInterval interval = [time doubleValue];
                NSDate *capturedDate = [NSDate dateWithTimeIntervalSinceReferenceDate:interval];
              
                measurement.dateCaptured = capturedDate;
                measurement.captureTimeZone = [[NSString alloc] initWithUTF8String:(const char *) sqlite3_column_text(statement, 9)];
                measurement.uid = [[NSString alloc] initWithUTF8String:(const char *) sqlite3_column_text(statement, 10)];
                
                const void *bytes = sqlite3_column_blob(statement, 11);
                int length = sqlite3_column_bytes(statement, 11);
                measurement.deviceInfo = [[NSData alloc] initWithBytes:bytes length:length];
                
                const void *rawBytes = sqlite3_column_blob(statement,12);
                int lenghtofrawdata = sqlite3_column_bytes(statement, 12);
                measurement.deviceRawData = [[NSData alloc]initWithBytes:rawBytes length:lenghtofrawdata];
                
                [arraymeasure addObject:measurement];
            }
            
        }
        
        NSString *querySQLst = [NSString stringWithFormat:
                                @"SELECT * from ZCIMeasurementValue"];
        const char *query_stmtst = [querySQLst UTF8String];
        
        if (sqlite3_prepare_v2(sqlite3database,
                               query_stmtst, -1, &statement, NULL) == SQLITE_OK)
        {
            
            
            while (sqlite3_step(statement) == SQLITE_ROW)
            {
                CIMeasurementValue *measurementValue = [[CIAppDelegate sharedDelegate].applianceManager addNew:ENTITY_MEASUREMENT_VALUE withMOC:[NSManagedObjectContext MR_defaultContext]];
                
                measurementValue.typeId = [NSNumber numberWithInt:sqlite3_column_int(statement, 3)];
                NSString *measurementIndex = [NSString stringWithUTF8String:(const char *)sqlite3_column_text(statement, 4)];
                measurementValue.measurement = arraymeasure[[measurementIndex intValue] -1 ];
                measurementValue.value = [NSNumber numberWithFloat:sqlite3_column_double(statement, 5)];
                if (sqlite3_column_text(statement, 6) != nil) {
                    measurementValue.name = [NSString stringWithUTF8String:(const char *)sqlite3_column_text(statement, 6)];
                }
                if (sqlite3_column_text(statement, 7) != nil) {
                    measurementValue.uid = [NSString stringWithUTF8String:(const char *)sqlite3_column_text(statement, 7)];
                }
                measurementValue.unit = [NSString stringWithUTF8String:(const char *)sqlite3_column_text(statement, 8)];
                [arraymeasVal addObject:measurementValue];
            }
            
        }
        
        for (CIMeasurement *object in arraymeasure) {
            
            NSString *uid = [object valueForKey:@"uid"];
            NSMutableArray *valuesArray = [[NSMutableArray alloc]init];
            
            for (CIMeasurementValue *obj in arraymeasVal) {
                
                if ([obj.measurement.uid isEqualToString:uid]) {
                    [valuesArray addObject:obj];
                }
                
            }
            
            object.values = [NSSet setWithArray:valuesArray];
        }
        
        sqlite3_finalize(statement);
    }

    [[NSManagedObjectContext MR_defaultContext] save:&apperror];
    
    if ([filemanager fileExistsAtPath:filename]) {
        [[NSFileManager defaultManager] removeItemAtPath:filename error:&apperror];
    }

}

#pragma mark - State Restoration

/*
 Currently, the State Restoration feature is used to restore an AdHoc Measurement procedure or a Health Session that is currently occuring
 */
- (BOOL) application:(UIApplication*)application shouldSaveApplicationState:(NSCoder*)coder
{
	/*
	 Check if a Health Session is in progress. In that case store its presenter and interactor states
	 */
//	if([CISettings HSExternalMeasurement])
//	{
		[CIHealthSessionPresenter encodeWithCoder:coder];
		[CIHealthSessionInteractor encodeWithCoder:coder];
//	}
	
	return YES;
}

- (BOOL) application:(UIApplication*)application shouldRestoreApplicationState:(NSCoder*)coder
{
	BOOL shouldRestore;
	
	/*
	 Retrieve the Bundle Version Key so we can check if the restoration data is from an older version of the App that would not make sense to restore. This might be the case after we have made significant changes to the view hierarchy
	 */
	NSString* currentVersion = [NSBundle mainBundle].infoDictionary[@"CFBundleVersion"];
	NSString* restorationAppVersion = [coder decodeObjectForKey:UIApplicationStateRestorationBundleVersionKey];

	shouldRestore = [restorationAppVersion isEqualToString:currentVersion];
	
	if(shouldRestore)
	{
		/*
		 We are ok with the bundle version. Now check if there's the case a Health Session in progress. In that case we should only restore the state if the session is not outdated
		 */
//		if([CISettings HSExternalMeasurement])
//		{
			/*shouldRestore = */[CIHealthSessionInteractor decodeWithCoder:coder];
			
			if(shouldRestore)
			{
				/*
				 The session is still valid - proceed the restoration process
				 */
				[CIHealthSessionPresenter decodeWithCoder:coder];
			}
//		}
	}
	
	return shouldRestore;
}

#pragma mark - Finish Launching

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions//this method is called after the State Restoration process
{
    // Set the interval at which to check for updates while in the background.
    [[UIApplication sharedApplication] setMinimumBackgroundFetchInterval:UIApplicationBackgroundFetchIntervalMinimum];

    [self getPrerequisitePermissions];

    // Make this configurable
    _isUsingSingleAppMode = YES;
    
    [self activateGuidedAccess:YES];
    
	[Flurry logEvent:@"App_started"];
    

    return YES;
}

#pragma mark - Opening URL

- (BOOL) application:(UIApplication*)application openURL:(NSURL*)url options:(NSDictionary<NSString*, id>*)options//- (BOOL) application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication annotation:(id)annotation
{
	@try
	{
		if (url.query)
		{
			/*
			 Measurement app returned data in the call back url. Unpack the data and post it in a notification
			 */
			NSString* launchInfo = [CIUniversal urlDecodeSymbolConvert:url.query];
			DLog(@"Data received: %@", launchInfo);
			NSArray* infoArray = [launchInfo componentsSeparatedByString:@"&"];
			
			BOOL glooko = [options[UIApplicationLaunchOptionsSourceApplicationKey] isEqualToString:@"com.glookoinc.GlookoFDA"];
			NSDictionary* notificationInfo = @{@"key" : infoArray, @"glookoIsUsed" : @(glooko)};
			
			if(glooko)
			{
				ADHOCLog(@"Redirecting from Glooko with URL: %@", url);
			}

			if([CISettings HSExternalMeasurement])
			{
				/*
				 A health session is in progress
				 */
				[[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_HS_APP_DATA_RECEIVED object:self userInfo:notificationInfo];
			}
			else
			{
				/*
				 There is no health sesssion - the data is an adhoc measurement
				 */
				[[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_APP_DATA_RECEIVED object:self userInfo:notificationInfo];
			}
		}
	}
	@catch (NSException *exception)
	{
		[Flurry logError:@"openURL" message:@"Exception" exception:exception];
	}

	return YES;
}

#pragma mark - States Transitioning

- (void) applicationDidBecomeActive:(UIApplication *)application
{
	application.applicationIconBadgeNumber = 0;

	//(@"became active");
	
	[self.applianceManager handleApplicationBecomeActive];
	[self resumeActiveState:YES];
	
	NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
	[center postNotification:[NSNotification notificationWithName:@"appDidEnterForeground" object:nil]];
	
}

- (void) resumeActiveState:(BOOL)passcodeOk
{
	_isAppStartup = NO;
	
	if (_applianceManager.isActivated) {
		[self activateGuidedAccess:YES];
	}
	else {
		// Get user permission for audio/video record now
		// before we activate and enable guided access.
		[self getPrerequisitePermissions];
	}
	
	BOOL checkForWaitingCall = YES;
	if ([self callWasWaitingAndTimedOut]) {
		_loginAction = CILoginActionNone;
		_videoCallPending = NO;
		checkForWaitingCall = NO;
	}
	
	if (checkForWaitingCall) {
		_pendingVideoCallCheckTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(onPendingVideoCallCheckTimerTicked:) userInfo:nil repeats:NO];
	}
}

- (BOOL) callWasWaitingAndTimedOut
{
	NSString *callWaitingMeetingID = [CISettings callWaitingMeetingID];
	if (callWaitingMeetingID && callWaitingMeetingID.length > 0) {
		NSDate *callWaitingTime = [CISettings callWaitingTime];
		if (callWaitingTime) {
			NSTimeInterval timeElapsed = [callWaitingTime timeIntervalSinceNow];
			DLog(@"Waiting call timeElapsed: %g", timeElapsed);
			if (timeElapsed < -CALL_WAITING_TIMEOUT_SECONDS) {
				return YES;
			}
		}
	}
	
	return NO;
}

- (void) applicationWillEnterForeground:(UIApplication *)application
{
	if (_applianceManager.isActivated)
	{
		[_applianceManager refreshThresholds];
	}

	[[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_APP_GOING_TO_BACKGROUND object:nil];
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
	if (_alertIncomingCall && [self isPasscodeRequired]) {
		// App went to background while incoming call alert is awaiting response.
		// Close it and then show it again when user logs back in. This is to prevent
		// alert from appearing on top of passcode screen.
		[_alertIncomingCall dismissWithClickedButtonIndex:1 animated:YES];
		_alertIncomingCall = nil;
		_loginAction = CILoginActionShowVideoCallAlert;
	}
	
	if ([self checkAndShowPasscodeRequired]) {
		if (_lastMeetingReturnError) {
			_lastMeetingReturnError = 0;
			
			// To prevent the "Leave Meeting" error UIAlertView popup from loading the home screen while
			// the PIN psscode screen is active.
			//[[ZoomSDK sharedSDK] setZoomRootController:nil];
		}
	}

	NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
	[center postNotification:[NSNotification notificationWithName:@"appDidEnterBackground" object:nil]];
	
}

#pragma mark - Local Notifications

- (void) application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification
{
    //("local userInfo: %@", notification.userInfo);
	
	// A more specific event to updated the UI would be nice here...
    [[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_DATA_UPDATED object:_applianceManager];
    NSLog(@"This is ******************* %@",notification.alertBody);
    if (notification.userInfo) {
        NSString *notificationType = [notification.userInfo objectForKey:REMINDER_INFO_KEY_TYPE];
        if ([notificationType isEqualToString:REMINDER_TYPE_VIDEO_CALL]) {
            return; // Return and handle the video call.
        }
    }

	if(application.applicationState == UIApplicationStateActive) {
		UINavigationController* rootNav = (UINavigationController*)self.window.rootViewController;
		[CISessionNotificationManager handleNotification:notification navigationController:rootNav];
	}
}

#pragma mark - Guided Access

- (void) activateGuidedAccess:(BOOL)state
{
    if (_isUsingSingleAppMode && (_applianceManager.isActivated || state == NO)) {
        _guidedAccessRetryCount = 0;
        [self tryActivateGuidedAccess:state];
    }
}

- (void) tryActivateGuidedAccess:(BOOL)state
{
#if TARGET_IPHONE_SIMULATOR
    //(@"Guided access not available in simulator. Requested state: %d", state);
#else
    dispatch_async(dispatch_get_main_queue(), // Queue this on the main thread
    ^{
        @try {
            //("UIAccessibilityIsGuidedAccessEnabled(): %d", UIAccessibilityIsGuidedAccessEnabled());
            BOOL currentState = UIAccessibilityIsGuidedAccessEnabled();
            if (state != currentState) {
                UIAccessibilityRequestGuidedAccessSession(state,  ^(BOOL didSucceed) {
                    if (didSucceed ) {
                        if (state) {
                            //(@"Entered guided access");
                        } else {
                            //(@"Exited guided access");
                        }
                        //("UIAccessibilityIsGuidedAccessEnabled(): %d", UIAccessibilityIsGuidedAccessEnabled());
                    } else {
                        if (state) {
                            //(@"Failed to enter guided access (attempt: %d)", _guidedAccessRetryCount+1);
                            if (_guidedAccessRetryCount < 30) {
                                _guidedAccessRetryCount++;
                                [self startRetryTimer];
                            }
                        } else {
                            //(@"Failed to exit guided access");
                        }
                    }
                });
            }
        }
        @catch (NSException *exception) {
            //(@"Exception: %@", exception);
            [Flurry logError:@"tryActivateGuidedAccess" message:@"Exception" exception:exception];
        }
        @finally {
        }
   });
#endif
}

- (void) startRetryTimer
{
    if(!_guidedAccessRetryTimer){
        _guidedAccessRetryTimer  = [NSTimer scheduledTimerWithTimeInterval:0.1 target:self selector:@selector(onRetryTimerTicked:) userInfo:nil repeats:NO];
        [_guidedAccessRetryTimer fire];
    }
}

- (void) stopRetryTimer
{
    [_guidedAccessRetryTimer invalidate];
    _guidedAccessRetryTimer = nil;
}

- (void) onRetryTimerTicked:(NSTimer*)timer
{
    [self tryActivateGuidedAccess:YES];
    [self stopRetryTimer];
}

#pragma mark - Background Fetches

- (void) application:(UIApplication*)application performFetchWithCompletionHandler:(void (^)(UIBackgroundFetchResult))completion
{
	[self.applianceManager performSynchronizationForEvent:CISynchronizationEventFull withCompletion:completion];
}

- (BOOL) tryHandleHubNotification:(NSDictionary*)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completion
{
	/*
	 Preconditions
	 */
    NSDictionary *data = userInfo[@"data"];
    if(![data isKindOfClass:[NSDictionary class]])
        return NO;
	
    NSDictionary *patientDeviceNotification = data[@"PatientDeviceNotification"];
    if(!patientDeviceNotification)
        return NO;

	BOOL handled;
	NSString *action = [patientDeviceNotification objectForKey:@"Action"];
	if(!action)
		return NO;

	/*
	 Try to handle the notification
	 */
	if([action isEqualToString:@"PatientDeviceDecommissionRequested"])
	{
		/*
		 Decommission
		 */
		[self handleDecommissionNotificationWithCompletion:completion];
		handled = YES;
	}
	else if([action isEqualToString:@"CaringNoteAdded"])
	{
		/*
		 Caring note
		 */
		handled = [self handleCaringNoteNotification:patientDeviceNotification];
		completion(handled ? UIBackgroundFetchResultNewData : UIBackgroundFetchResultFailed);
	}
	else
	{
		/*
		 Possible, one of the synchronization events
		 */
		handled = [self handleSynchronizationNotificationForAction:action withCompletion:completion];
	}
	
    return handled;
}

- (void) handleDecommissionNotificationWithCompletion:(void (^)(UIBackgroundFetchResult))completion
{
	[self.applianceManager handleDecommissionUploadingPendingItems:YES completion:
	 
	 ^(BOOL success)
	 {
		 if(success)
			 completion(UIBackgroundFetchResultNoData);
		 else
			 completion(UIBackgroundFetchResultFailed);
	 }];
}

- (BOOL) handleCaringNoteNotification:(NSDictionary*)notification
{
	BOOL handled = NO;
	
	id data = notification[@"Data"];
	if([data isKindOfClass:[NSDictionary class]])
	{
		id text = [data valueForKey:@"text"];
		if([text isKindOfClass:[NSString class]])
		{
			[self.applianceManager addCaringNote:text];
			handled = YES;
		}
	}
	
	return handled;
}

- (BOOL) handleSynchronizationNotificationForAction:(NSString*)action withCompletion:(void (^)(UIBackgroundFetchResult))completion
{
	/*
	 Check if we received one of sync events
	 */
	BOOL handled = YES;
	
	if ([action isEqualToString:@"DeviceSyncRequested"])
	{
		/*
		 Full synchronization
		 */
		[self.applianceManager performSynchronizationForEvent:CISynchronizationEventFull withCompletion:completion];
	}
	else if([action isEqualToString:@"PatientDeviceSettingsChanged"])
	{
		/*
		 Device settings synchronization
		 */
		[self.applianceManager performSynchronizationForEvent:CISynchronizationEventDeviceSettings withCompletion:completion];
	}
	else if([action isEqualToString:@"PatientProfileChanged"])
	{
		/*
		 Patient data synchronization
		 */
		[self.applianceManager performSynchronizationForEvent:CISynchronizationEventPatientData withCompletion:completion];
	}
	else if([action isEqualToString:@"PatientCalendarChanged"])
	{
		[self.applianceManager performSynchronizationForEvent:CISynchronizationEventPatientCalendar withCompletion:completion];
	}
	else if([action isEqualToString:@"PatientThresholdsChanged"])
	{
		[self.applianceManager performSynchronizationForEvent:CISynchronizationEventPatientThreshold withCompletion:completion];
	}
	else
	{
		handled = NO;
		completion(UIBackgroundFetchResultFailed);
	}
	
	return handled;
}

- (BOOL) tryHandleHubVideoCallNotification:(NSDictionary*)userInfo
{
    NSDictionary *data = [userInfo objectForKey:@"data"];
    if (!(data && [data respondsToSelector:@selector(objectForKey:)])) {
        return NO;
    }
    
    NSDictionary *call = [data objectForKey:@"call"];
    if (call && [call respondsToSelector:@selector(objectForKey:)]) {
        // Video call notification from HUB
        //        call =         {
        //            customerID = 2471;
        //            data = "<null>";
        //            meetingID = 918234659;
        //            patientID = 483;
        //            patientUID = "af739834-3088-428d-b070-7c52fc06cd25";
        //            title = "Min, Ad is calling you";
        //        };
        _meetingID = [[call objectForKey:@"meetingID"] stringValue];
        _videoCallMessage = [call objectForKey:@"title"];
        if (_videoCallMessage) {
            NSString *str1 = _videoCallMessage;
            NSRange range = [str1 rangeOfString:@"is calling you"];
            if (range.location != NSNotFound) {
                NSString *newString = [str1 substringToIndex:range.location];
                NSLog(@"%@",newString);
                _videoCallMessage = @"";
                _videoCallMessage = [NSString stringWithFormat:NSLocalizedString(@"%@ is calling you", nil),newString];
            } else {
                NSLog(@"= is not found");
            }
        }
        if (!_videoCallMessage) {
            //convert english into frech langauge ---- Om Bhagwan
            _videoCallMessage = NSLocalizedString(@"Someone is calling you.", nil);
        }
        DLog(@"Received video call notification from HUB - meetingID: %@, title: %@", _meetingID, _videoCallMessage);
        return YES;
    }
    
    return NO;
}

- (void) showAlertIncomingCall:(BOOL)isDeferred
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self dismisGeneralAlert];
        
        if (isDeferred) {
            // Deferred check for pending video call. Bail if it's already been handled.
            if (!_videoCallPending)
                return;
            //(@"calltest starting a deferred live call");
        }
        else {
            DLog(@"Incoming call showAlertIncomingCall");
            [CIAlertSoundPlayer play:@"constellation"];
        }
        
        if (!_alertIncomingCall) {
            //convert english into frech langauge --- Om Bhagwan
            _alertIncomingCall = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Incoming Call", nil) message:_videoCallMessage delegate:self cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
            [_alertIncomingCall show];
        }
    });
}

- (void) onPendingVideoCallCheckTimerTicked:(NSTimer*)timer
{
    if (_videoCallPending && _isPasscodeScreenActive) {
        _loginAction = CILoginActionShowVideoCallAlert;
    }
    else {
        [self showAlertIncomingCall:YES];
    }
}

- (void) alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex == 0) {
        //(@"calltest starting live call after prompt");
        dispatch_async(dispatch_get_main_queue(), ^{
            [self startLiveCall];
        });
        [CIAlertSoundPlayer stop];
    }
    _alertIncomingCall = nil;
}

- (void) startLiveCall
{
    if ([self isPasscodeRequired] && [self checkAndShowPasscodeRequired:YES]) {
        [[ZoomSDK sharedSDK] setZoomRootController:_passcodeNavController];
    }
    else {
        [[ZoomSDK sharedSDK] setZoomRootController:_homeNavController];
    }
    
    [CISettings setCallWaitingMeetingID:@""];
    _videoCallPending = NO;
    _lastMeetingReturnError = ZoomSDKMeetError_Success;
    
    ZoomSDKMeetingService *ms = [[ZoomSDK sharedSDK] getMeetingService];
    if (!ms) {
        // Try re-inititializing Zoom just once
        //(@"Couldn't get meeting service. Trying to re-initialize Zoom...");
        _zoomInitialized = NO;
        [self initZoom];
        ms = [[ZoomSDK sharedSDK] getMeetingService];
    }
    
    if (ms)
    {
        ms.delegate = self;
		
		CIConnectionInfo* connectionInfo = [self.applianceManager getConnectionInfo];
        ZoomSDKMeetError ret = [ms joinMeeting:_meetingID displayName:connectionInfo.patient.firstName];
        
        // Possible return codes from above:
//        //Success
//        ZoomSDKMeetError_Success                    = 0,
//        //Incorrect meeting number
//        ZoomSDKMeetError_IncorrectMeetingNumber     = 1,
//        //Meeting Timeout
//        ZoomSDKMeetError_MeetingTimeout             = 2,
//        //Network Unavailable
//        ZoomSDKMeetError_NetworkUnavailable         = 3,
//        //Client Version Incompatible
//        ZoomSDKMeetError_MeetingClientIncompatible  = 4,
//        //User is Full
//        ZoomSDKMeetError_UserFull                   = 5,
//        //Meeting is over
//        ZoomSDKMeetError_MeetingOver                = 6,
//        //Meeting does not exist
//        ZoomSDKMeetError_MeetingNotExist            = 7,
//        //Meeting has been locked
//        ZoomSDKMeetError_MeetingLocked              = 8,
//        //Meeting Restricted
//        ZoomSDKMeetError_MeetingRestricted          = 9,
//        //JBH Meeting Restricted
//        ZoomSDKMeetError_MeetingJBHRestricted       = 10,
//        
//        //Invalid Arguments
//        ZoomSDKMeetError_InvalidArguments           = 99,
//        //Unknown error
//        ZoomSDKMeetError_Unknown                    = 100,
        
        NSString* statusText;
        switch (ret) {
            case ZoomSDKMeetError_Success:
                statusText = @"ZoomSDKMeetError_Success: Success";
                break;
            case ZoomSDKMeetError_IncorrectMeetingNumber:
                statusText = @"ZoomSDKMeetError_IncorrectMeetingNumber: Incorrect meeting number";
                break;
            case ZoomSDKMeetError_MeetingTimeout:
                statusText = @"ZoomSDKMeetError_MeetingTimeout: Meeting Timeout";
                break;
            case ZoomSDKMeetError_NetworkUnavailable:
                statusText = @"ZoomSDKMeetError_NetworkUnavailable: Network Unavailable";
                break;
            case ZoomSDKMeetError_MeetingClientIncompatible:
                statusText = @"ZoomSDKMeetError_MeetingClientIncompatible: Client Version Incompatible";
                break;
            case ZoomSDKMeetError_UserFull:
                statusText = @"ZoomSDKMeetError_UserFull: User is Full";
                break;
            case ZoomSDKMeetError_MeetingOver:
                statusText = @"ZoomSDKMeetError_MeetingOver: Meeting is over";
                break;
            case ZoomSDKMeetError_MeetingNotExist:
                statusText = @"ZoomSDKMeetError_MeetingNotExist: Meeting does not exist";
                break;
            case ZoomSDKMeetError_MeetingLocked:
                statusText = @"ZoomSDKMeetError_MeetingLocked: Meeting has been locked";
                break;
            case ZoomSDKMeetError_MeetingRestricted:
                statusText = @"ZoomSDKMeetError_MeetingRestricted: Meeting Restricted";
                break;
            case ZoomSDKMeetError_MeetingJBHRestricted:
                statusText = @"ZoomSDKMeetError_MeetingJBHRestricted: JBH Meeting Restricted";
                break;
            case ZoomSDKMeetError_InvalidArguments:
                statusText = @"ZoomSDKMeetError_InvalidArguments: Invalid Arguments";
                break;
            case ZoomSDKMeetError_Unknown:
                statusText = @"ZoomSDKMeetError_Unknown: Unknown error";
                break;
            default:
                statusText = @"Unknown";
                break;
        }

        // Maybe show an alert? Other error handling logic.
        // For now, just log it.
        //(@"calltest ms.joinMeeting returned: %@", statusText);
        
        //[self stopVideoCallRetryTimer];
        if (ret != ZoomSDKMeetError_Success) {
            [Flurry logError:@"ZoomSDK" message:statusText error:nil];
        }
    }
    else {
        //(@"calltest getMeetingService returned nil");
        //convert into english to frech ---- Om Bhagwan
        [self showGeneralAlert:NSLocalizedString(@"Unable to get the meeting service.", nil) withTitle:NSLocalizedString(@"Incoming Call", nil)];
//        if (_videoCallRetryCount < 20) {
//            _videoCallRetryCount++;
//            [self startVideoCallRetryTimer];
//        }
    }
}

- (void) initZoom
{
    if (_zoomInitialized) {
        return;
    }
    
    //1. Set ZoomSDK Domain
    [[ZoomSDK sharedSDK] setZoomDomain:kZoomSDKDomain];
    //2. Set ZoomSDK Root Navigation Controller
    //[[ZoomSDK sharedSDK] setZoomRootController:_homeNavController];
    //3. ZoomSDK Authorize
    ZoomSDKAuthService *authService = [[ZoomSDK sharedSDK] getAuthService];
    if (authService)
    {
        authService.delegate = self;
        
        authService.clientKey = kZoomSDKAppKey;
        authService.clientSecret = kZoomSDKAppSecret;
        
        [authService sdkAuth];
    }
    
    //DLog(@"ZoomSDK version: %@", [ZoomSDK sharedSDK].version);
    _zoomInitialized = YES;
}


- (void)onMobileRTCAuthReturn:(ZoomSDKAuthError)returnValue
{
    NSLog(@"onMobileRTCAuthReturn %d", returnValue);
    
    if (returnValue != ZoomSDKAuthError_Success)
    {
        NSString *message = [NSString stringWithFormat:NSLocalizedString(@"SDK authentication failed, error code: %zd", @""), returnValue];
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"" message:message delegate:self cancelButtonTitle:NSLocalizedString(@"OK", @"") otherButtonTitles:NSLocalizedString(@"Retry", @""), nil];
        [alert show];
    }
    else
    {
        ZoomSDKAuthService *authService = [[ZoomSDK sharedSDK] getAuthService];
        if (authService)
        {
//            [authService loginWithEmail:kZoomSDKEmail password:kZoomSDKPassword];
        }
    }
}

    
//- (void) startVideoCallRetryTimer
//{
//    _videoCallRetryTimer  = [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(onVideoCallRetryTimerTicked:) userInfo:nil repeats:NO];
//}
//
//- (void) stopVideoCallRetryTimer
//{
//    [_videoCallRetryTimer invalidate];
//    _videoCallRetryTimer = nil;
//    _videoCallRetryCount = 0;
//}

//- (void) onVideoCallRetryTimerTicked:(NSTimer*)timer
//{
//    //(@"calltest retrying live call after prompt - attempt:%d", _videoCallRetryCount);
//    [self startLiveCall];
//}

- (void) showMainView
{
    _isShowMainViewWithPasscodeCheck = NO;
    _isReconfigurationMode = NO;
    _isConnectionAvailable = YES;
    _homeScreenHasAppeared = YES;
    
    [self finishShowMainView];
}

    
- (void) showMainViewWithPasscodeCheck
{
    _isShowMainViewWithPasscodeCheck = YES;
    _isReconfigurationMode = NO;
    _isConnectionAvailable = YES;
    _homeScreenHasAppeared = YES;
    
    if (!([self checkAndShowPasscodeRequired] || _isPasscodeScreenActive))
    {
        // No passcode screen was needed - proceed to home dashboard.
        //[self finishShowMainView];

        _isShowMainViewWithPasscodeCheck = NO;
        
        _homeNavController = [self resetRootNavigationControllerWithController:nil];
        
        [self.applianceManager showHomeScreen];
        
        [self initZoom];
        
        [self registerForPushNotifications];
    }
}
	
- (void) finishShowMainView
{
    _isShowMainViewWithPasscodeCheck = NO;

//	UIViewController* main = [[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIHomeViewController"];
	_homeNavController = [self resetRootNavigationControllerWithController:nil];
	[self.applianceManager showHomeScreen];
	
    [self initZoom];

	[self registerForPushNotifications];
}

- (void) showMainViewWithActivation
{
    _isShowMainViewWithPasscodeCheck = NO;
    _isReconfigurationMode = NO;
    _isConnectionAvailable = YES;
    _homeScreenHasAppeared = YES;
    
    [self finishShowMainView];
}


- (void) showPeripheralSettings
{
    UIViewController* settingsViewController = [[UIStoryboard storyboardWithName:@"PeripheralSettings" bundle:nil] instantiateInitialViewController];
    
    self.window.rootViewController = settingsViewController;
}

    
- (void) returnToMainView
{
    _isReconfigurationMode = NO;
	_homeNavController = [self resetRootNavigationControllerWithController:nil];
	[self.applianceManager showHomeScreen];
}

- (void) showActivationView
{
    [self showViewWithIdentifier:@"CIActivationCodeViewController"];
}

- (UINavigationController*) showViewWithIdentifier:(NSString*)identifier
{
    UIStoryboard* storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    UIViewController* viewController = [storyboard instantiateViewControllerWithIdentifier:identifier];

	return [self resetRootNavigationControllerWithController:viewController];
}

- (RestorableNavigationController* _Nonnull) resetRootNavigationControllerWithController:(UIViewController* _Nullable)viewController
{
	RestorableNavigationController* navigationController;
	
	if(viewController)
		navigationController = [[RestorableNavigationController alloc] initWithRootViewController:viewController];
	else
		navigationController = [[RestorableNavigationController alloc] init];
	
	self.window.rootViewController = navigationController;
	
	return navigationController;
}

- (void) customizeDefaultStyles
{
    //[[CIButton appearance] setBackgroundImage:[[UIImage imageNamed:@"ButtonBlue.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(75, 1, 75, 1) resizingMode:UIImageResizingModeStretch] forState:UIControlStateNormal];
    
    [[CIButton appearance] setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [[UILabel appearance] setTextColor:[UIColor colorWithRed:0.33 green:0.33 blue:0.33 alpha:1]];
}

- (BOOL) tryLaunchMeasurementAppWithType:(CIMeasurementType)type
{
	BOOL useGluko = NO;
	if(type == CIMeasurementTypeBloodSugar)
	{
		CIBloodGlucoseApplication bloodGlucoseApplication = [CISettings bloodGlucoseApplication];
		useGluko = (bloodGlucoseApplication == CIBloodGlucoseApplicationGlooko);
	}
	
	NSString* latestGlukoMeasurement = nil;
	NSString* iHealthEmail = nil;
	BOOL proceedLaunch = YES;
	
	if(useGluko)
		latestGlukoMeasurement = [CISettings latestGlookoMeasurement];
	else
	{
		iHealthEmail = [CISettings iHealthEmail];
		if(iHealthEmail.length == 0)
		{
			/*
			 No iHealth email
			 */
            //convert into english to french lanaguage ---- Om Bhagwan
			[self showGeneralAlert:NSLocalizedString(@"The iHealth account for this device is not available", nil) withTitle:NSLocalizedString(@"Use Device", nil)];
			proceedLaunch = NO;
		}
	}

	BOOL launched = NO;
	
	if(proceedLaunch)
	{
		launched = [self launchMeasurementAppByType:type iHealthEmail:iHealthEmail useGlooko:useGluko withLatestGlookoMeasurement:latestGlukoMeasurement];

		if(!launched)
		{
			/*
			 App not installed
			 */
            //convert into english to french langauge --- Om Bhagwan
			[self showGeneralAlert:NSLocalizedString(@"The software for this wireless device is not installed.", nil) withTitle:NSLocalizedString(@"Use Device", nil)];
		}
	}

    return launched;
}

- (void) launchAppURL:(NSURL*)url
{
    if (_isUsingSingleAppMode && UIAccessibilityIsGuidedAccessEnabled()) {
        UIAccessibilityRequestGuidedAccessSession(NO,  ^(BOOL didSucceed) {
            if (didSucceed ) {
                //(@"exited guided access");
            } else {
                //(@"failed to exit guided access");
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 0.25 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            [[UIApplication sharedApplication] openURL:url];
        });
        });
    }
    else {

        // Note: For unknown reason, Guided Access might be hold by target app, e.g. iHealth.
        // Try grab the Guide Access first then release, so that unlock that app.
        UIAccessibilityRequestGuidedAccessSession(YES,  ^(BOOL didSucceed) {
            UIAccessibilityRequestGuidedAccessSession(NO,  ^(BOOL didSucceed) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 0.25 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{

        [[UIApplication sharedApplication] openURL:url];
                });
            });
        });
    }
}

- (BOOL) launchMeasurementAppByType:(CIMeasurementType)type
					   iHealthEmail:(NSString*)iHealthEmail
						  useGlooko:(BOOL)glooko
		withLatestGlookoMeasurement:(NSString*)latestGlookoMeasurementUUID
{
	NSString *urlCallBack = @"ciconnect://com.careinnovations.CiAppliance";
	NSString* launchInfo;
    
    _cancelledmeasurement = [[CIManualMeasurement alloc] init];
    
    NSDate* dateCaptured = [NSDate date];
    _cancelledmeasurement.value1 = -9999.99;
    _cancelledmeasurement.value2 = -9999.99;;
    _cancelledmeasurement.value3 = -9999.99;;
    _cancelledmeasurement.value4 = -9999.99;;
    _cancelledmeasurement.dateCaptured = dateCaptured;
    


    switch (type)
	{
        case CIMeasurementTypeWeight:
        {
            launchInfo = [NSString stringWithFormat:@"com.ihealthlabs.hs://com.ihealthlabs.hs?SingleAppFlag=%d&CallBackUrl=%@&AccountName=%@", _isUsingSingleAppMode, urlCallBack, iHealthEmail];
            _cancelledmeasurement.type = CIMeasurementTypeWeight;

            break;
		}
			
        case CIMeasurementTypeBloodPressure:
        {
            launchInfo = [NSString stringWithFormat:@"com.ihealthlabs.bp://ihealthbp?SingleAppFlag=%d&CallBackUrl=%@&AccountName=%@", _isUsingSingleAppMode, urlCallBack, iHealthEmail];
            _cancelledmeasurement.type = CIMeasurementTypeBloodPressure;

            break;
		}
			
        case CIMeasurementTypeOxygen:
        {
            launchInfo = [NSString stringWithFormat:@"com.ihealthlabs.spo2://com.ihealthlabs.spo2?SingleAppFlag=%d&CallBackUrl=%@&AccountName=%@", _isUsingSingleAppMode, urlCallBack, iHealthEmail];
            _cancelledmeasurement.type = CIMeasurementTypeOxygen;

            break;
		}

        case CIMeasurementTypeBloodSugar:
        {
            /*
			 Launch one of glucose-meter applications
			 */
			if(glooko)
			{
				/*
				 Glooko
				 */
				launchInfo = [NSString stringWithFormat:@"glooko://%@", latestGlookoMeasurementUUID];
				ADHOCLog(@"Launching Glooko with the latest measurement: %@; %@", latestGlookoMeasurementUUID, launchInfo);
			}
			else
			{
				/*
				 iHealth
				 */
				launchInfo = [NSString stringWithFormat:@"com.ihealthlabs.bg://ihealthbp?SingleAppFlag=%d&CallBackUrl=%@&AccountName=%@", _isUsingSingleAppMode, urlCallBack, iHealthEmail];
			}

            _cancelledmeasurement.type = CIMeasurementTypeBloodSugar;

            break;
		}
			
        case CIMeasurementTypeTemperature:
		{
			/*
			 Launch iHealth Thermometer app
			 */
			launchInfo = [NSString stringWithFormat:@"com.ihealthlabs.btm://com.ihealthlabs.btm?SingleAppFlag=%d&CallBackUrl=%@&AccountName=%@", _isUsingSingleAppMode, urlCallBack, iHealthEmail];

            _cancelledmeasurement.type = CIMeasurementTypeTemperature;

			break;
		}
			
        case CIMeasurementTypePedometer:
        {
            /*
             Launch iHealth Pedometer app
             */
            launchInfo = [NSString stringWithFormat:@"com.ihealthlabs.am://com.ihealthlabs.am?SingleAppFlag=%d&CallBackUrl=%@&AccountName=%@", _isUsingSingleAppMode, urlCallBack, iHealthEmail];
            _cancelledmeasurement.type = CIMeasurementTypePedometer;

            break;
        }
			
        case CIMeasurementTypePeakFlow:
        {
            _cancelledmeasurement.type = CIMeasurementTypePeakFlow;
            break;
        }
        default:
        {
            // No app for this measurement type - just start polling the cloud for data.
            //(@"No application for measurement type: %d ...", type);
			launchInfo = nil;
        }
    }
	
	BOOL launched = NO;
	
	if(launchInfo)
	{
		NSURL* launchUrl = [NSURL URLWithString:launchInfo];
		if ([[UIApplication sharedApplication] canOpenURL:launchUrl])
		{
			[self launchAppURL:launchUrl];
			launched = YES;
		}
		else
		{
			ADHOCLog(@"External app is failed to launch");
		}
	}
	
    return launched;
}

- (void) tryStartHealthSession:(void(^_Nonnull)(void))completion
{
	[[CIHealthSessionManager sharedManager] getNextAvailableHealthSession:
	 ^(CIHealthSession* healthSession)
	{
		NSAssert([NSThread isMainThread], @"Must be the main thread");
		
		if(healthSession != nil && [healthSession availableNow])
		{
			[[CIHealthSessionPresenter sharedPresenter] setHealthSessionWireframe:[[CIHealthHarmonySessionWireframe alloc] init]];
			[[CIHealthSessionInteractor sharedInteractor] startSession:healthSession];
		}
		else
		{
			/*
			 There is no session available. Check for default Session
			 */
            NSString *sessionName = [CISettings sessionName];
            __block NSString* message = @"";

            
            NSString * language = [[NSLocale preferredLanguages] objectAtIndex:0];
            if ([language isEqualToString:@"fr-US"]) {
                if([[CISettings sessionName]  isEqual: @"Health Session"]) {
                    sessionName = @"Séance de santé";
                }
            }
            else if ([language isEqualToString:@"en-US"] || [language isEqualToString:@"en-ES"]||[language isEqualToString:@"en-GB"])
            {
                if([[CISettings sessionName]  isEqual: @"Health Session"]) {
                    sessionName = @"Health Session";
                }
            }
            else
            {
                sessionName =  @"Sesión de salud";
            }
            
            [[CIHealthSessionManager sharedManager] getDefaultHealthSessionWithProtocol:^(CIDefaultSession *defaultsession)
             {
                 
                 if(defaultsession != nil)
                 {
                     [[CIHealthSessionPresenter sharedPresenter] setHealthSessionWireframe:[[CIHealthHarmonySessionWireframe alloc] init]];
                     [[CIHealthSessionInteractor sharedInteractor] startdefaultSession:defaultsession];
                 }
                 else
                 {
                     if(healthSession != nil && SETTINGS_SHOW_SESSION_START_TIME([CISettings dashboardFlags]))
                     {
                         message = [NSString stringWithFormat:NSLocalizedString(@"This %@ will not be available until %@.", @""),
                                    sessionName,
                                    [NSDate shortTimeStringFromDate:healthSession.calendarItem.scheduleDate]];
                     }
                     else
                     {
                         message = [NSString stringWithFormat:NSLocalizedString(@"You have no pending %@", @""), sessionName];
                         
                         _alertMessage = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Notice", @"")
                                                                    message:message delegate:nil
                                                          cancelButtonTitle:NSLocalizedString(@"Dismiss", @"")
                                                          otherButtonTitles:nil];
                         
                         [_alertMessage show];

                     }
                     
                 }
                 
             }];
			
		}
		
	}];

    completion();

}

- (void) activateSingleAppMode:(BOOL)activate completion:(void(^_Nullable)())completion
{
    /*
     Activate-deactivate guided access
     */
    UIAccessibilityRequestGuidedAccessSession(activate, ^(BOOL didSucceed)
                                              {
                                                  DLog(@"Single app mode %@: %@", activate ? @"activation" : @"deactivation", didSucceed ? @"Success" : @"Failure");
                                                  
                                                  if(completion)
                                                  {
                                                      /*
                                                       For some reason, sometimes we're experiencing problems that assumably caused by issues of disabling SA mode. In order to confirm/disprove this assumption, try to wait one second after this handler is invoked and before transferring control back to the completion handler
                                                       */
                                                      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                                                          completion();
                                                      });
                                                  }
                                              });
}


- (void) showGeneralAlert:(NSString* _Nullable)message withTitle:(NSString* _Nonnull)title
{
    // Dismis a previous message if it is still there
    [self dismisGeneralAlert];
    _alertMessage = [[UIAlertView alloc] initWithTitle:title message:message delegate:nil cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
    [_alertMessage show];
}

- (void) dismisGeneralAlert
{
    if (_alertMessage) {
        // Dismiss the alert if it is showing.
        [_alertMessage dismissWithClickedButtonIndex:1 animated:YES];
        _alertMessage = nil;
    }
}

#pragma mark - Reachability

- (void) reachabilityChanged:(NSNotification*)notification
{
	AFNetworkReachabilityStatus status = [notification.userInfo[AFNetworkingReachabilityNotificationStatusItem] integerValue];
	[self toggleConnectionStateWithReachabilityStatus:status];
}

- (void) toggleConnectionStateWithReachabilityStatus:(AFNetworkReachabilityStatus)reachabilityStatus
{
    BOOL possiblyReachable = reachabilityStatus != AFNetworkReachabilityStatusNotReachable;
    
    if(_isConnectionAvailable != possiblyReachable){

		_isConnectionAvailable = possiblyReachable;
		
		//(@"reachability: status = %d", reachabilityStatus);
		
		[[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_CONNECTION_STATE_CHANGED object:nil];
    }
}

//- (void) trySubmitOfflineHealthSessions
//{
//    if(_submittingAnswers || _healthSessionIsSubmittingAnswers)
//        return;
//    
//    NSArray* completedAnswers = [self.applianceManager getAllCompletedHealthSessionAnswers];
//    
//    if(completedAnswers.count > 0){
//        
//        _submittingAnswers = YES;
//        
//        CIHealthSessionAnswer* firstAnswer = [completedAnswers firstObject];
//        
//        [self.applianceManager submitHealthSessionWithAnswer:firstAnswer completion:^(BOOL sussess, NSError * error) {
//            
//            _submittingAnswers = NO;
//            [self performSelector:@selector(trySubmitOfflineHealthSessions) withObject:nil afterDelay:0.2];
//        }];
//        
//    }
//}

- (void) getPrerequisitePermissions
{
    // Audio record
    if([[AVAudioSession sharedInstance] respondsToSelector:@selector(requestRecordPermission:)]) {
        [[AVAudioSession sharedInstance] performSelector:@selector(requestRecordPermission:)
          withObject:^(BOOL granted) {
              if (granted) {
                  //(@"Audio record permission granted");
              }
              else {
                  //(@"Audio record permission denied");
              }
          }];
    }
    
    // Video capture
    if ([AVCaptureDevice respondsToSelector:@selector(requestAccessForMediaType: completionHandler:)]) {
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if (granted) {
                //(@"Video capture permission granted");
            }
            else {
                //(@"Video capture permission denied");
            }
        }];
    }
}

- (void)application:(UIApplication *)application willChangeStatusBarFrame:(CGRect)newStatusBarFrame {
    for(UIWindow *window in [[UIApplication sharedApplication] windows])
    {
        if([window.class.description isEqual:@"UITextEffectsWindow"])
        {
            DLog(@"Removing constraints on: %@", window.class);
            [window removeConstraints:window.constraints];
        }
    }
}

#pragma mark - ZoomSDKAuthDelegate

- (void)onZoomSDKAuthReturn:(ZoomSDKAuthError)returnValue
{
    NSLog(@"onZoomSDKAuthReturn %d", returnValue);
}

#pragma mark - ZoomSDKMeetingServiceDelegate

- (void)onMeetingReturn:(ZoomSDKMeetError)error internalError:(NSInteger)internalError
{
    NSLog(@"onMeetingReturn:%d, internalError:%d", error, internalError);
    [_alertIncomingCall dismissWithClickedButtonIndex:0 animated:YES];
    _alertIncomingCall = nil;
    _lastMeetingReturnError = error;
}

- (void)onMeetingStateChange:(ZoomSDKMeetingState)state
{
    NSLog(@"onMeetingStateChange:%d", state);
    if(state == ZoomSDKMeetingState_Idle){
        [_alertIncomingCall dismissWithClickedButtonIndex:0 animated:YES];
        _alertIncomingCall = nil;
        if ([UIApplication sharedApplication].applicationState == UIApplicationStateActive) {
            if (_passcodeViewController && _passcodeViewController.isLaunchingVideoCall) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                    [_passcodeViewController closeAfterVideoCall];
                    _isPasscodeScreenActive = NO;
                    _passcodeNavController = nil;
                    _passcodeViewController = nil;
                });
            }
        }
    }
}

#pragma mark - Passcodes

- (BOOL) promptForConfigrationPasscodeWithCompletion:(CIPasscodeEnteredCompletionBlock _Nonnull)completion
{
	if (_applianceManager.isActivated && !_isPasscodeScreenActive) {
		_isPasscodeScreenActive = YES;
		KKPasscodeViewController *vc = [[KKPasscodeViewController alloc] initWithNibName:nil bundle:nil];
		vc.mode = KKPasscodeModeAltCode;
		vc.altPasscode = [CISettings getCustomerNumber:[_applianceManager getConnectionInfo]];
        vc.altPromptMessage = NSLocalizedString(@"Please enter your Configuration PIN", nil);
		vc.hideCancel = NO;
		vc.delegate = self;
		// vc.edgesForExtendedLayout = UIRectEdgeNone;
		
		_passcodeCompletion = completion;
		
		UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
		UINavigationController* rootNav = (UINavigationController*)self.window.rootViewController;
		
		[rootNav presentViewController:nav animated:YES completion:nil];
		return YES;
	}
	
	return NO;
}

#pragma mark - Background Processing and other queueing

@synthesize isolationQueue = _isolationQueue;

- (NSOperationQueue*) isolationQueue
{
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		_isolationQueue = [[NSOperationQueue alloc] init];
		_isolationQueue.name = @"CI Isolation queue";
		_isolationQueue.maxConcurrentOperationCount = 1;
	});
	
	return _isolationQueue;
}

@synthesize persistenceBackgroundProcessingQueue = _persistenceBackgroundProcessingQueue;

- (NSOperationQueue*) persistenceBackgroundProcessingQueue
{
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		_persistenceBackgroundProcessingQueue = [[NSOperationQueue alloc] init];
		_persistenceBackgroundProcessingQueue.name = @"CI Persistence Background Processing queue";
		_persistenceBackgroundProcessingQueue.maxConcurrentOperationCount = 1;
	});
	
	return _persistenceBackgroundProcessingQueue;
}

#pragma mark - Crash reporting

- (void) setupCrashHandlers
{
	NSSetUncaughtExceptionHandler(&uncaughtExceptionHandler);
}

void uncaughtExceptionHandler(NSException *exception)
{
	NSLog(@"CRASH: %@", exception);
	NSLog(@"Stack Trace: %@", [exception callStackSymbols]);
	[Flurry logError:@"Uncaught Exception" message:@"CRASH:" exception:exception];
}

#pragma mark - Termination

- (void) applicationWillTerminate:(UIApplication*)application
{
	[[UIApplication sharedApplication] cancelAllLocalNotifications];
	[MagicalRecord cleanUp];
}

@end


@implementation CIAppDelegate (PasscodesInternal)

#pragma mark - Passcodes Internal

- (BOOL) isPasscodeRequired
{
	return [[KKPasscodeLock sharedLock] isPasscodeRequired];
}

- (BOOL) checkAndShowPasscodeRequired
{
	return [self checkAndShowPasscodeRequired:NO];
}

- (BOOL) checkAndShowPasscodeRequired:(BOOL)isLaunchingVideoCall
{
	if (_passcodeViewController) {
		[_passcodeViewController finishLaunchingVideoCall];
		return YES;
	}
	
	if (_applianceManager.isActivated && !_isPasscodeScreenActive)
	{
		_isPasscodeScreenActive = YES;
		_passcodeViewController = [[KKPasscodeViewController alloc] initWithNibName:nil bundle:nil];
		_passcodeViewController.mode = KKPasscodeModeEnter;
		_passcodeViewController.hideCancel = YES;
		_passcodeViewController.delegate = self;
		// _passcodeViewController.edgesForExtendedLayout = UIRectEdgeNone;
		_passcodeViewController.isLaunchingVideoCall = isLaunchingVideoCall;
		
		_passcodeCompletion = nil;
		
		_passcodeNavController = [[UINavigationController alloc] initWithRootViewController:_passcodeViewController];
		UINavigationController* rootNav = (UINavigationController*)self.window.rootViewController;
		
		// Don't animate if we're launching the video call - animation looks funny with the animation of video screen.
		[rootNav presentViewController:_passcodeNavController animated:!isLaunchingVideoCall completion:nil];
		
		return YES;
	}
	
	return NO;
}

- (void)didPasscodeEnteredCorrectly:(KKPasscodeViewController*)viewController
{
	_isPasscodeScreenActive = NO;
	_passcodeNavController = nil;
	_passcodeViewController = nil;
	//[[ZoomSDK sharedSDK] setZoomRootController:_homeNavController];
	if (viewController.mode == KKPasscodeModeAltCode) {
		// The KKPasscodeModeAltCode was used with the 4 digit customer number as
		// the passcode.
		if (_passcodeCompletion) {
			_passcodeCompletion(YES);
		}
	}
	else if (_isShowMainViewWithPasscodeCheck) {
		[self finishShowMainView];
	}
	else if (_isAppStartup) {
		[self resumeActiveState:YES];
	}
	
	if ([self callWasWaitingAndTimedOut]) {
		_loginAction = CILoginActionNone;
		_videoCallPending = NO;
	}
	
	[self handleLoginAction];
}

- (void) handleLoginAction
{
	switch (_loginAction) {
		case CILoginActionShowVideoCallAlert:
			[self showAlertIncomingCall:NO];
			break;
			
		default:
			break;
	}
	
	_loginAction = CILoginActionNone;
}

- (void)didPasscodeEnteredIncorrectly:(KKPasscodeViewController*)viewController
{
	DLog(@"Incorrect passcode");
	_passcodeNavController = nil;
	_passcodeViewController = nil;
	//[[ZoomSDK sharedSDK] setZoomRootController:_homeNavController];
	[self passcodeFailedWithDeletingData:NO];
	if (viewController && viewController.mode == KKPasscodeModeAltCode) {
		[self handleLoginAction];
	}
}

- (void) passcodeViewClosed:(KKPasscodeViewController*)viewController
{
	DLog(@"begin _isShowMainViewWithPasscodeCheck: %d", _isShowMainViewWithPasscodeCheck);
	_passcodeNavController = nil;
	_passcodeViewController = nil;
	//[[ZoomSDK sharedSDK] setZoomRootController:_homeNavController];
	_isPasscodeScreenActive = NO;
	if (viewController && viewController.userCanceled && _loginAction != CILoginActionNone) {
		[self handleLoginAction];
	}
	else if (_isShowMainViewWithPasscodeCheck) {
		[self finishShowMainView];
	}
	//    [self checkAndLaunchReachability:YES];
}

- (void)shouldEraseApplicationData:(KKPasscodeViewController*)viewController
{
	[self passcodeFailedWithDeletingData:YES];
}

- (void) passcodeFailedWithDeletingData:(BOOL)deleteData
{
	DLog(@"Failed passcode");
	if (_passcodeCompletion) {
		DLog(@"Failed passcode with completion");
		_passcodeCompletion(NO);
	}
}

@end


@implementation CIAppDelegate (RemoteNotifications)

#pragma mark - Remote Notifications (Pushes)

- (void) registerForPushNotifications
{
	UIApplication* application = [UIApplication sharedApplication];
	
	UIUserNotificationSettings *settings = [UIUserNotificationSettings settingsForTypes:(UIUserNotificationTypeBadge | UIUserNotificationTypeSound |UIUserNotificationTypeAlert) categories:nil];
	[application registerUserNotificationSettings:settings];
}

- (void) application:(UIApplication *)application didRegisterUserNotificationSettings:(UIUserNotificationSettings *)notificationSettings
{
	//(@"NotificationSettings received: %@", notificationSettings);
	//register to receive notifications
	[application registerForRemoteNotifications];
}

- (void)application:(UIApplication*)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData*)deviceToken
{
	/*
	 We have received a new APNs token
	 */
	[self tryRegisterForHubMessagingUsingDeviceToken:deviceToken];
}

- (void)application:(UIApplication*)application didFailToRegisterForRemoteNotificationsWithError:(NSError*)error
{
	// If we get here, the app could not obtain a device token. In that case,
	// the user can still send messages to the server but the app will not
	// receive any push notifications when other users send messages to the
	// same chat room.
	
	NSLog(@"Failed to get token, error: %@", error);
#if !TARGET_IPHONE_SIMULATOR
	// Similator will always display an error.
	LogError(error);
	[Flurry logError:@"PNS" message:NSLocalizedString(@"Failed to register for Push Notification Service", nil) error:error];
	[self showGeneralAlert:[NSString stringWithFormat:NSLocalizedString(@"Failed to register for Push Notification Service. Error details: %@ %@", nil), error.localizedFailureReason, error.localizedDescription] withTitle:NSLocalizedString(@"Push Notifications", nil)];
#endif
}

- (void) application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler
{
	
    //NSLog(@"\n\n\n\n\nPUSH NOTIFICATION IS RECEIVED: %@\n\n\n\n\n", userInfo);
	if(self.applianceManager.isDecommissioning || !self.applianceManager.isActivated)
	{
		
        NSLog(@"%s..userInfo=%@",__FUNCTION__,userInfo);
        
		completionHandler(UIBackgroundFetchResultFailed);
	}
	else
	{
		if(![self tryHandleHubNotification:userInfo fetchCompletionHandler:completionHandler])
		{
			if([self tryHandleHubVideoCallNotification:userInfo])
			{
				[self handleVideoCallNotification:application];
				completionHandler(UIBackgroundFetchResultNewData);
			}
			else
				completionHandler(UIBackgroundFetchResultNoData);
		}
	}
    
}

- (void) handleVideoCallNotification:(UIApplication *)application
{
	switch (application.applicationState) {
		case UIApplicationStateInactive:
			DLog(@"Incoming call UIApplicationStateInactive");
			[CIAlertSoundPlayer play:@"constellation"];
			// fall through...
		case UIApplicationStateBackground:
			_videoCallPending = YES;
			if (_isPasscodeScreenActive) {
				_loginAction = CILoginActionShowVideoCallAlert;
			}
			[CISettings setCallWaitingMeetingID:_meetingID];
			[CISettings setCallWaitingTime:[NSDate date]];
			[self sendLocalIncomingCallNotification];
			//(@"calltest UIApplicationStateBackground - no action taken");
			////(@"calltest %@", userInfo);
			break;
			
		default:
			[[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_VIDEO_CALL_RECEIVED object:nil];
			if (_isPasscodeScreenActive && [self isPasscodeRequired]) {
				DLog(@"Incoming call passcode screen active");
				[CIAlertSoundPlayer play:@"constellation"];
				_loginAction = CILoginActionShowVideoCallAlert;
			}
			else {
				DLog(@"show alert");
				[self showAlertIncomingCall:NO];
			}
			break;
	}
}

- (void) sendLocalIncomingCallNotification
{
	if ([CISettings isSilentPeriodNow]) {
		return;
	}
	
    UILocalNotification *ln = [[UILocalNotification alloc] init];
	ln.fireDate = [NSDate date];
	ln.timeZone = [NSTimeZone defaultTimeZone];
	ln.soundName = @"constellation.wav";
	ln.alertAction = @"View";
	ln.alertBody = _videoCallMessage;
	NSDictionary *userInfo = [NSDictionary dictionaryWithObjectsAndKeys:
							  REMINDER_TYPE_VIDEO_CALL, REMINDER_INFO_KEY_TYPE,
							  nil];
	ln.userInfo = userInfo;
	[[UIApplication sharedApplication] scheduleLocalNotification:ln];
}
	
#pragma mark - Hub Messaging system

- (void) tryRegisterForHubMessagingUsingDeviceToken:(NSData*)deviceToken
{
#if TARGET_IPHONE_SIMULATOR
	//(@"PNS not available in simulator.");
#else

	NSURL *messagingHubUrl = [CISettings hubMessagingUrl];
	
	if(!messagingHubUrl)
		return;

	NSString *uniqueId = [CISettings hubMessagingId];
	NSString *secret = [CISettings hubMessagingSecret];
	
	if (uniqueId.length <= 0 || secret.length <= 0)
	{
		// We need to register for notifications and save uniqueId and secret for this device.
		[CIHubMessagingServices registerForHubNotificationsWithServerUrl:messagingHubUrl
															 deviceToken:deviceToken
															  completion:
		 ^(BOOL success, NSDictionary* response, NSError *error)
		{
			if(success)
			{
				DLog(@"jsonResponse: %@", response);
			
				// Save new id and secret
				NSString *newUniqueId = response[@"Id"];
				NSString *newSecret = response[@"Secret"];
				
				[CISettings setHubMessagingId:newUniqueId];
				[CISettings setHubMessagingSecret:newSecret];
			}
			else
			{
				NSLog(@"%@", error);
			}
		}];
	}
	else
	{
		// We are already registered for notifications.
		// Check for updated uniqueId and secret for this device.
		[CIHubMessagingServices updateHubNotificationsWithServerUrl:messagingHubUrl
														   uniqueId:uniqueId
															 secret:secret
														deviceToken:deviceToken
														 completion:^(BOOL success, NSDictionary* response, NSError *error)
		{
			if(!success)
				NSLog(@"%@", error);
		}];
	}
#endif
}

@end
