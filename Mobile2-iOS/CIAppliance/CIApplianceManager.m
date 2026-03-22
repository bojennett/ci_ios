//
//  CIApplianceManager.m
//  CIAppliance
//
//  Created by Di Chen on 9/11/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIApplianceManager.h"
#import "CISettings.h"
#import "CIAppliance-Swift.h"


#define ACTIVATION_VERSION @"4.0.0"

#define HEALTH_SESSION_SCHEDULE_WINDOW 8
#define HEALTH_SESSION_RESCHEDULE_DAYINTERVAL 2


@interface CIApplianceManager() <NSXMLParserDelegate>
{
    BOOL _settingConnectionType;
    BOOL _isSubmittingAnswer;
    NSTimer* _houseKeepingTimer;
}

@property(nonatomic, strong) ActivationInteractor* activationInteractor;
@property (nonatomic, strong) PatientConfiguration * patientConfiguration;
@property(nonatomic, strong) ConfigurationInteractor* configurationInteractor;
@property(nonatomic, strong) VitalsInteractor* vitalsInteractor;

@property(nonatomic, strong) HomePresenter* homePresenter;
@property(nonatomic, strong) SynchronizationPresenter* synchronizationPresenter;
@property(nonatomic, strong) DecommissionPresenter* decommissionPresenter;
@property(nonatomic, strong) AuthorizationPresenter* authorizationPresenter;

@property(nonatomic, assign) BOOL decommissioning;

// WCJ HHM659
@property(atomic) BOOL readyForSession;

@end


@implementation CIApplianceManager

@dynamic isDecommissioning;

- (id) init
{
    self = [super init];
    if(self)
	{
        // WCJ HHM659
        _readyForSession = false;

        NSNotificationCenter* notificationCenter = [NSNotificationCenter defaultCenter];
        [notificationCenter addObserver:self selector:@selector(onBecomeActive:) name:UIApplicationDidBecomeActiveNotification object:nil];
        [notificationCenter addObserver:self selector:@selector(onEnteredBackground:) name:UIApplicationDidEnterBackgroundNotification object:nil];
		
		self.authorizationPresenter = [[AuthorizationPresenter alloc] init];
		
		self.activationInteractor = [[ActivationInteractor alloc] init];
        self.patientConfiguration = [[PatientConfiguration alloc] init];
		self.configurationInteractor = [[ConfigurationInteractor alloc] init];
		self.homePresenter = [[HomePresenter alloc] init];
		self.vitalsInteractor = [[VitalsInteractor alloc] init];
		
		self.synchronizationPresenter = [[SynchronizationPresenter alloc] initWithActivation:self.activationInteractor.activated];
		
		self.decommissionPresenter = [[DecommissionPresenter alloc] init];
    }
    
    return self;
}

- (void) dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - public methods


// WCJ HHM659
-(BOOL) isReadyForSession{
    return _readyForSession;
}

- (void) handleApplicationBecomeActive
{
	@synchronized(self)
	{
		if(!self.decommissioning)
		{
            // WCJ HHM659
            _readyForSession = false;
			[self.synchronizationPresenter performSynchronizationForEvent:SynchronizationEventFull
														   withCompletion:
			 ^(UIBackgroundFetchResult result, BOOL requiresDecommission)
			 {
                 // WCJ HHM659
                 _readyForSession = true;
                 [[NSNotificationCenter defaultCenter] postNotificationName:@"SYNCHRONIZATION_IS_COMPLETE" object:self];
                 
				 if(requiresDecommission)
				 {
					 [self handleDecommissionUploadingPendingItems:NO
														completion:NULL];
				 }
			 }];
		}
	}
}

- (void) performSynchronizationForEvent:(CISynchronizationEvent)synchronizationEvent
						 withCompletion:(void (^ _Nonnull)(UIBackgroundFetchResult))completion
{
	@synchronized(self)
	{
		if(self.decommissioning)
			completion(UIBackgroundFetchResultFailed);
		else
		{
			[self.synchronizationPresenter performSynchronizationForEvent:(SynchronizationEvent)synchronizationEvent
														   withCompletion:
			 ^(UIBackgroundFetchResult result, BOOL requiresDecommission)
			 {
				 if(requiresDecommission)
				 {
					 [self handleDecommissionUploadingPendingItems:(synchronizationEvent != CISynchronizationEventFull)
														completion:NULL];
				 }

				 completion(result);
			 }];
		}
	}
}

#pragma mark - Activation

- (BOOL) isActivated
{
	return self.activationInteractor.activated;
}

- (void) applyActivationCode:(NSString*)activationCode withCompletion:(void(^_Nonnull)())handler
{
	return [self.activationInteractor applyActivationCode:activationCode withCompletion:handler];
}

- (NSString* _Nullable) appliedActivationCode
{
	return [self.activationInteractor appliedActivationCode];
}

- (void) activateDeviceWithCompletion:(void (^)(BOOL, NSError *))completion
{
	if(![self appliedActivationCode])
	{
		/*
		 Impossible to proceed with activation not having the activation code being applied
		 */
		if(completion)
		{
			NSDictionary* userInfo = @{@"reason" : @"Impossible to proceed with activation not having the activation code being applied"};
			NSError* error = [NSError errorWithDomain:@"" code:0 userInfo:userInfo];
			
			dispatch_async(dispatch_get_main_queue(), ^{
				completion(false, error);
			});
		}
	}
	else
	{
		/*
		 There is a valid applied activation code. Proceed with the activation
		 */
		NSAssert(self.birthdate, @"Can not activate without birthdate");
		
		[self.activationInteractor activateWithDateOfBirth:self.birthdate
												completion:
		 ^(BOOL success, NSError * _Nullable error)
		{
			if(success)
			{
				[self.configurationInteractor updateThresholdsForUser:^(BOOL success, NSError * error) {}];
				[self.vitalsInteractor updatePatientVitals:^(BOOL success, NSArray * _Nullable errors) {}];
				 
				[self.patientConfiguration updateDeviceSettingsForCurrentCustomer:
				 ^(BOOL success, BOOL decommissionRequired, NSError * _Nullable error)
				{
					NSAssert(!decommissionRequired, @"Decommission can not be required on a device that has just been activated");
					
					if(completion)
					{
						dispatch_async(dispatch_get_main_queue(),
									   ^
						{
							completion(success, error);
						});
					}
				}];
				
				[self.synchronizationPresenter handleActivation];
			}
			else
			{
				if(completion)
				{
					dispatch_async(dispatch_get_main_queue(),
								   ^
					{
						completion(success, error);
					});
				}
			}
		}];
	}
}

#pragma mark - Decommission

- (BOOL) isDecommissioning
{
	@synchronized(self) {
		return self.decommissioning;
	}
}

- (void) handleDecommissionUploadingPendingItems:(BOOL)uploadPendingItems completion:(void(^)(BOOL success))completion
{
	BOOL alreadyStarted = NO;
	
	/*
	 Check is the decommission process to have already been started
	 */
	@synchronized(self) {
		
		if(!self.decommissioning)
		{
			/*
			 The process hasn't been started yet; start it now
			 */
			self.decommissioning = YES;
		}
		else
		{
			/*
			 The process has already been engaged
			 */
			alreadyStarted = YES;
		}
	}

	/*
	 Start the decommissioning progess if it hasn't been started yet
	 */
	if(alreadyStarted)
	{
		if(completion)
			completion(NO);
	}
	else
	{
		/*
		 Start up a background task in case the decommission will take too long
		 */
		UIApplication* application = [UIApplication sharedApplication];
		
		UIBackgroundTaskIdentifier backgroundTask = [application beginBackgroundTaskWithExpirationHandler:
													 ^
		{
			[application endBackgroundTask:backgroundTask];
		}];
		
		/*
		 Perform the actual decommission
		 */
		[self performDecommissionUploadingPendingItems:uploadPendingItems completion:
		 ^(BOOL success)
		{
			/*
			 Reset the in-progress flag
			 */
			@synchronized(self)
			{
				self.decommissioning = NO;
			}
	
			if(completion)
				completion(success);
			
			[application endBackgroundTask:backgroundTask];
		}];
	}
}

- (void) performDecommissionUploadingPendingItems:(BOOL)uploadPendingItems completion:(void(^)(BOOL success))completion
{
	[self stopHouseKeepingTimer];
	
	/*
	 Perform the decommission in a background queue because it can take some time while all the pending operations and network calls will be finished
	 */
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0),
				   ^
	{
		/*
		 Block the UI
		 */
		UIAlertView* __block blockingHUD;
		
		dispatch_sync(dispatch_get_main_queue(),
					  ^
		{
			blockingHUD = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Decommission...", nil) delegate:nil cancelButtonTitle:nil otherButtonTitles:nil];
			[blockingHUD show];
		});
		
		/*
		 Cancel and finalize current synchronization modue work
		 */
		[self.synchronizationPresenter handleDecommission];

		/*
		 At this point all timer operations are guaranteed to have been finished, as well as all the sync-related work. Kill any API calls are currently running
		 */
		[[HTTPClient sharedHTTPClient] cancelAllTasksAndWait];
		
		/*
		 Unblock the UI
		 */
		dispatch_sync(dispatch_get_main_queue(),
					  ^
		{
			[blockingHUD dismissWithClickedButtonIndex:0 animated:YES];
		});
		
		/*
		 All timers, network calls and handlers are finished now, and there are no new ones to be seeded. Upload pending items if it's needed and perform the decommission
		 */
		void(^decommission)(void) = ^
		{
			/*
			 Perform the decommission itself
			 */
			[self.decommissionPresenter decommission:
			 ^()
			{
				dispatch_async(dispatch_get_main_queue(),
							   ^
				{
					[[CIAppDelegate sharedDelegate] showActivationView];
					
					if(completion)
						completion(YES);
				});
			}];
		};
		
		dispatch_async(dispatch_get_main_queue(), ^{
			
			if(uploadPendingItems)
			{
				[self.synchronizationPresenter uploadPendintItems:
				 ^(BOOL success)
				{
					decommission();
				}];
			}
			else
				decommission();
		});
	});
}

#pragma mark - Other

// Replace short term hack to update thresholds.
- (void) refreshThresholds
{
	[self.configurationInteractor updateThresholdsForUser:^(BOOL success, NSError * error) {
		
	}];
}

- (BOOL) addOrUpdateMeasurementValueFromDic:(NSMutableDictionary*)dic withMOC:(NSManagedObjectContext*)moc
{
    BOOL changed = NO;
    
    NSString* measurementUid = [[dic objectForKey:@"measurementUid"] uppercaseString];
	CIMeasurement* measurement = [self getMeasurementByUid:measurementUid withMOC:moc];
	
    NSNumber* typeId = [NSNumber numberWithInteger: [[dic objectForKey:@"typeID"] integerValue]];
    double value = [[dic objectForKey:@"value"] doubleValue];
    
    if (([typeId intValue] == CIMeasurementValueTypePulse) && (value < MIN_BPM)) {
        // Don't save any "0" Pulse values downloaded from VCS
        return NO;
    }

	NSSet<CIMeasurementValue*>* measurementValues = measurement.values;
	CIMeasurementValue* measurementValue = [[measurementValues filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId = %@", typeId]] anyObject];
	if(!measurementValue)
	{
        changed = YES;
        measurementValue = [NSEntityDescription insertNewObjectForEntityForName:ENTITY_MEASUREMENT_VALUE inManagedObjectContext:moc];
		[measurement addValuesObject:measurementValue];
    }
	
    if (!measurementValue.typeId || measurementValue.typeId.integerValue != [typeId integerValue]) {
        measurementValue.typeId = [NSNumber numberWithInteger:[typeId integerValue]];
        
        if(!changed)
            changed = YES;
    }
    
    if(!measurementValue.value || measurementValue.value.doubleValue != value){
        measurementValue.value = [NSNumber numberWithDouble:value];
        
        if(!changed)
            changed = YES;
    }
    
    NSString* uom = [dic objectForKey:@"uom"];
    if (!measurementValue.unit || ![measurementValue.unit isEqualToString:uom]) {
        measurementValue.unit = uom;
        
        if(!changed)
            changed = YES;
    }
    
    if(changed){
        NSError* error;
        //[moc save:&error];
        [moc MR_saveToPersistentStoreAndWait];
        
        if(error){
            NSLog(@"%@", error.localizedDescription);
        }
    }
    
    return changed;
}

- (BOOL) removeOldMeasurementsWithMOC:(NSManagedObjectContext*)moc
{
    BOOL dataChanged = NO;
    NSDate *cutoffDate = [[NSDate date] dateByAddingTimeInterval:-DAYS_REMOVE_OLD_MEASUREMENTS_AFTER*24*60*60];
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"dateCaptured < %@ ", cutoffDate];
    NSArray* oldData = [self performFetch:ENTITY_MEASUREMENT withPredicate:predicate withSorts:nil withMOC:moc];
    if (oldData.count > 0)
	{
        for (CIMeasurement* m in oldData)
		{
            [moc deleteObject:m];

            NSError* error;
            [moc MR_saveToPersistentStoreAndWait];
            
            if(error){
                NSLog(@"%@", error.localizedDescription);
            }
        }
        dataChanged = YES;
    }
    
    return dataChanged;
}

- (NSArray*) getAllMeasurementsWithMOC:(NSManagedObjectContext*)moc
{
    NSSortDescriptor* sort = [NSSortDescriptor sortDescriptorWithKey:@"dateCaptured" ascending:NO];
    
    return [self performFetch:ENTITY_MEASUREMENT withPredicate:nil withSorts:@[sort] withMOC:moc];
}

- (id) getMostRecentMeasurementByType:(CIMeasurementType)type afterDate:(NSDate*)afterDate
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"type = %@ AND dateCaptured > %@ ", [NSNumber numberWithInteger:type], afterDate];
    NSSortDescriptor* sort = [NSSortDescriptor sortDescriptorWithKey:@"dateCaptured" ascending:NO];
    return [self performFetchTop1:ENTITY_MEASUREMENT withPredicate:predicate withSorts:@[sort]];
}

- (id) getMostRecentMeasurementByType:(CIMeasurementType)type
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"type = %@", [NSNumber numberWithInteger:type]];
    //NSSortDescriptor* sort = [NSSortDescriptor sortDescriptorWithKey:@"dateCaptured" ascending:NO];
    
    
    return [CIMeasurement MR_findFirstWithPredicate:predicate sortedBy:@"dateCaptured" ascending:NO];
}

- (id) getMeasurementByType:(CIMeasurementType)type dateCapturedUtc:(NSDate*)dateCaptured
{
    NSDate *startDate = [dateCaptured dateByAddingTimeInterval:-10];
    NSDate *endDate = [dateCaptured dateByAddingTimeInterval:10];
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"type = %@ AND dateCaptured >= %@ AND dateCaptured <= %@", [NSNumber numberWithInteger:type], startDate, endDate];
    NSSortDescriptor* sort = [NSSortDescriptor sortDescriptorWithKey:@"dateCaptured" ascending:NO];
    return [self performFetchTop1:ENTITY_MEASUREMENT withPredicate:predicate withSorts:@[sort]];
}

- (CIMeasurement*) getMeasurementByUid:(NSString *)measurementUid
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"uid ==[c] %@", measurementUid];
    
    return [CIMeasurement MR_findFirstWithPredicate:predicate];
    
}

- (CIMeasurement*) getMeasurementByUid:(NSString*)uid withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"uid ==[c] %@", uid];
    
    return [CIMeasurement MR_findFirstWithPredicate:predicate inContext:moc];
}

- (NSArray*) getAllRemindersWithMOC:(NSManagedObjectContext*)moc
{
    return [self performFetch:ENTITY_REMINDER withPredicate:nil withSorts:nil withMOC:moc];
}

- (NSArray*) getAllRecurrentReminders
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"(recurrenceId = %d OR recurrenceId = %d OR recurrenceId = %d) AND (endDate = nil OR endDate > %@)", CIReminderRecurrenceTypeDaily, CIReminderRecurrenceTypeWeekly, CIReminderRecurrenceTypeMonthly, [NSDate date]];
    
    return [self performFetch:ENTITY_REMINDER withPredicate:predicate withSorts:nil];
}

- (CIReminder*) getReminderById:(NSString*)uid
{
    return [CIReminder MR_findFirstByAttribute:@"uid" withValue:uid];
}

- (CIReminder*) getReminderById:(NSString*)uid withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"uid = %@", uid];
    return [self performFetchTop1:ENTITY_REMINDER withPredicate:predicate withSorts:nil withMOC:moc];
}

- (BOOL) addOrUpdateActionFromDic:(NSMutableDictionary*)dic withMOC:(NSManagedObjectContext*)moc
{
    BOOL changed = NO;
    
    NSString* reminderId = [dic objectForKey:@"reminderId"];
    NSNumber* actionOrder = [NSNumber numberWithInteger: [[dic objectForKey:@"order"] integerValue]];
    
    CIAction* action = [self getActionByReminderId:reminderId actionOrder:actionOrder withMOC:moc];
    
    if(!action){
        changed = YES;
        
        action = [NSEntityDescription insertNewObjectForEntityForName:ENTITY_ACTION inManagedObjectContext:moc];
    }
    
    if(!action.reminderId || ![action.reminderId isEqualToString:reminderId]){
        action.reminderId = reminderId;
        
        if(!changed)
            changed = YES;
    }
    
    if(!action.actionOrder || action.actionOrder.integerValue != [actionOrder integerValue]){
        action.actionOrder = [NSNumber numberWithInteger:[actionOrder integerValue]];
        
        if(!changed)
            changed = YES;
    }
    
    if(!action.componentID || ![action.componentID isEqualToString:[dic objectForKey:@"componentID"]]){
        action.componentID = [dic objectForKey:@"componentID"];
        
        if(!changed)
            changed = YES;
    }
    
    if(changed){
        NSError* error;
        [moc MR_saveToPersistentStoreAndWait];
        
        if(error){
            NSLog(@"%@", error.localizedDescription);
        }
    }
    
    return changed;
}

- (CIThreshold*) getThresholdByFieldType:(NSNumber*)fieldType
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"fieldType = %@", fieldType];
    
    return [self performFetchTop1:ENTITY_THRESHOLD withPredicate:predicate withSorts:nil];
}



- (CIThreshold*) getThresholdByFieldType:(NSNumber*)fieldType withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"fieldType = %@", fieldType];
    return [self performFetchTop1:ENTITY_THRESHOLD withPredicate:predicate withSorts:nil withMOC:moc];
}

- (CIThreshold*) getThresholdByThresholdId:(NSNumber*)thresholdId
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"thresholdId = %@", thresholdId];
    
    return [self performFetchTop1:ENTITY_THRESHOLD withPredicate:predicate withSorts:nil];
}

- (CIThreshold*) getThresholdByThresholdId:(NSNumber*)thresholdId withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"thresholdId = %@", thresholdId];
    
    return [self performFetchTop1:ENTITY_THRESHOLD withPredicate:predicate withSorts:nil withMOC:moc];
}

- (NSArray*) getActionsByReminderId:(NSString*)reminderId
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"reminderId = %@", reminderId];
    
    NSSortDescriptor* sort = [NSSortDescriptor sortDescriptorWithKey:@"actionOrder" ascending:YES];

    return [self performFetch:ENTITY_ACTION withPredicate:predicate withSorts:@[sort]];
}

- (CIAction*) getActionByReminderId:(NSString*)reminderId actionOrder:(NSNumber*)actionOrder withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"reminderId = %@ AND actionOrder = %@", reminderId, actionOrder];
    
    return [self performFetchTop1:ENTITY_ACTION withPredicate:predicate withSorts:nil withMOC:moc];
}

- (CIConnectionInfo* _Nonnull) getConnectionInfo
{
    CIConnectionInfo* connectionInfo = [CIConnectionInfo MR_findFirst];

	if(!connectionInfo)
		connectionInfo = [self createConnectionInfoInContext:NULL];
	
	return connectionInfo;
}

- (CIConnectionInfo* _Nonnull) getConnectionInfoWithMOC:(NSManagedObjectContext* _Nonnull)moc
{
    CIConnectionInfo* connectionInfo = [self performFetchTop1:ENTITY_CONNECTION_INFO withPredicate:nil withSorts:nil withMOC:moc];
	
	if(!connectionInfo)
		connectionInfo = [self createConnectionInfoInContext:moc];
	
	return connectionInfo;
}

- (CIConnectionInfo*) createConnectionInfoInContext:(NSManagedObjectContext* _Nullable)context
{
	if(!context)
		context = [NSManagedObjectContext MR_defaultContext];
	
	CIConnectionInfo* connectionInfo = [CIConnectionInfo MR_createEntityInContext:context];
	[context save:NULL];
	
	return connectionInfo;
}

- (void) applyPatient:(Patient*)patient
{
    [MagicalRecord saveWithBlockAndWait:^(NSManagedObjectContext *localContext) {
        
        CIConnectionInfo* connectionInfo = [self getConnectionInfoWithMOC:localContext];
        
        CIPatient* patientDB = connectionInfo.patient;
        if(!patientDB)
        {
            patientDB = [self addNew:@"CIPatient" withMOC:localContext];
            connectionInfo.patient = patientDB;
        }
        [patient setupPatientManagedObject:patientDB];
    }];
}

+ (NSData*) dataDecodedByRemovingInvalidCharacters:(NSData*)data
{
    NSString* dataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    dataString = [self stringDecodedByRemovingInvalidCharacters:dataString];

    //DLog(@"dataString: %@", dataString);
    
    return [dataString dataUsingEncoding:NSUTF8StringEncoding];
}

+ (NSString*) stringDecodedByRemovingInvalidCharacters:(NSString*)string
{
    if (!string) {
        return nil;
    }

    string = [string stringByReplacingOccurrencesOfString:@"&quot;" withString:@"\""];
    string = [string stringByReplacingOccurrencesOfString:@"&gt;" withString:@">"];
    string = [string stringByReplacingOccurrencesOfString:@"&lt;" withString:@"<"];
    string = [string stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    string = [string stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    string = [string stringByReplacingOccurrencesOfString:@"&#xD;" withString:@""];
    string = [string stringByReplacingOccurrencesOfString:@"&amp;" withString:@"&"];
    
    return string;
}

- (void) loadHealthSessionAnswerSetsWithServerUrl:(NSString*)serverUrl serialNumber:(NSString *)serialNumber sharedSecret:(NSString *)sharedSecret answerSetIds:(NSArray*)answerSetIds cultureIds:(NSArray*)cultureIds version:(NSInteger)version retryCount:(int)retry completion:(void (^)(BOOL, NSError *))completion
{

}

- (NSNumber*)randNumberWithLow:(int)low high:(int)high
{
    int rand = low + (int)(high - low)* arc4random_uniform(100)/100;
    
    return [NSNumber numberWithInt:rand];
}

- (NSFetchedResultsController *) measurementFetchedResultsControllerByType:(CIMeasurementType)type
{
    return [self measurementFetchedResultsControllerByType:type withMOC:[NSManagedObjectContext MR_defaultContext]];
}

- (NSFetchedResultsController *) measurementFetchedResultsControllerByType:(CIMeasurementType)type withMOC:(NSManagedObjectContext*)moc
{
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    
    NSEntityDescription *entity = [NSEntityDescription entityForName:ENTITY_MEASUREMENT inManagedObjectContext:moc];
    [fetchRequest setEntity:entity];
    
    //NSDate* startDate = [[NSDate date] dateByAddingTimeInterval:-*24*60*60];
    
    NSCalendar * calendar = [NSCalendar currentCalendar];
    
    NSDateComponents * components = [[NSDateComponents alloc] init];
    components.month = -6;
    
    NSDate * startDate = [calendar dateByAddingComponents:components toDate:[NSDate date] options:0];
    
    // 7/15/16 WCJ - added filtering by processingType on PeakFlow to supress duplicate entries in history list
    //NSPredicate* predicate = [NSPredicate predicateWithFormat:@"type = %@ AND dateCaptured > %@", [NSNumber numberWithInteger:type], startDate];
    NSPredicate* predicate;
    if (type == CIMeasurementTypePeakFlow) {
//        predicate = [NSPredicate predicateWithFormat:@"type = %@ AND dateCaptured > %@ AND processingType = %@", [NSNumber numberWithInteger:type], startDate, [NSNumber numberWithInteger:2]];
        predicate = [NSPredicate predicateWithFormat:@"type = %@ AND dateCaptured > %@", [NSNumber numberWithInteger:type], startDate];

    } else {
        predicate = [NSPredicate predicateWithFormat:@"type = %@ AND dateCaptured > %@", [NSNumber numberWithInteger:type], startDate];
    }
    [fetchRequest setPredicate:predicate];
    
    // Set the batch size to a suitable number.
    [fetchRequest setFetchBatchSize:20];
    
    // Edit the sort key as appropriate.
    NSSortDescriptor *sortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"dateCaptured" ascending:YES];
    [fetchRequest setSortDescriptors:@[sortDescriptor]];
    
    NSFetchedResultsController *aFetchedResultsController = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext:moc sectionNameKeyPath:nil cacheName:nil];
    
    return aFetchedResultsController;
}

- (CIHealthSession*) getHealthSessionByReminderUid:(NSString*)reminderUid
{
    return [self getHealthSessionByReminderUid:reminderUid withMOC:[[CIContextManager sharedManager] getContext]];
}

- (CIHealthSession*) getHealthSessionByReminderUid:(NSString*)reminderUid withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"reminderUid = %@", reminderUid];
    
    NSSortDescriptor* sort = [NSSortDescriptor sortDescriptorWithKey:@"startDate" ascending:YES];
    
    return [self performFetchTop1:ENTITY_HEALTH_SESSION withPredicate:predicate withSorts:@[sort] withMOC:moc];
}

- (CIHealthSession*) getHealthSessionByReminderUid:(NSString*)reminderUid startDate:(NSDate*)startDate withMOC:(NSManagedObjectContext*)moc
{
    NSPredicate* predicate = [NSPredicate predicateWithFormat:@"reminderUid = %@ AND startDate = %@", reminderUid, startDate];
    
    return [self performFetchTop1:ENTITY_HEALTH_SESSION withPredicate:predicate withSorts:nil withMOC:moc];
}

- (void) showHomeScreen
{
	[self.homePresenter present];
}

-(void) showHomeScreenWithactivation
{
    [self.homePresenter presentonActivationConfirmation];
}

- (void) addCaringNote:(NSString*)caringNote
{
	[self.homePresenter addCaringNote:caringNote];
}

- (NSArray*) getHealthSessionUpComingStartDatesByReminder:(CIReminder*)reminder
{
    if (reminder == nil) {
        return nil;
    }
    
    return [self getHealthSessionUpComingStartDatesByReminderType:[reminder.recurrenceId intValue] startDate:reminder.startDate endDate:reminder.endDate dayMask:reminder.dayMask numDatesMax:HEALTH_SESSION_SCHEDULE_WINDOW];
}

- (NSArray*) getHealthSessionUpComingStartDatesByReminderType:(CIReminderRecurrenceType) type startDate:(NSDate*)startDate endDate:(NSDate*)endDate dayMask:(NSString*)dayMask numDatesMax:(int)numDatesMax
{
    NSMutableArray* dates = [[NSMutableArray alloc] init];
    
    NSCalendar* calendar = [NSCalendar currentCalendar];
    NSDate* now = [NSDate date];
    //NSDate* lastSubmittedSessionDate = now;
    
    NSDateComponents* compNow = nil;
    NSDateComponents* compStart = nil;
    switch (type) {
        case CIReminderRecurrenceTypeDaily:
        {
            compStart = [calendar components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond) fromDate:startDate];
            
            compNow = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:now];
            compNow.hour = compStart.hour;
            compNow.minute = compStart.minute;
            compNow.second = compStart.second;
            NSDate* date = [calendar dateFromComponents:compNow];
            if([date compare:startDate] == NSOrderedAscending) {
                // Start date is in the fulture, bump date to start date
                date = startDate;
            }
            
            NSDateComponents *compOneDay = [[NSDateComponents alloc] init];
            compOneDay.day = 1;
            
            do {
                if([date compare:endDate] == NSOrderedDescending){
                    break;
                }
                
                //if ([date compare:lastSubmittedSessionDate] == NSOrderedDescending) {
                    [dates addObject:date];
                //}
                date = [calendar dateByAddingComponents:compOneDay toDate:date options:0];
            }
            while (dates.count < numDatesMax);
        }
            break;
            
        case CIReminderRecurrenceTypeWeekly:
        {
            // Sanity check the reminder daymask. Must have at least 1 "1" in it, otherwise loop below will hang.
            if (dayMask == nil || ![dayMask containsString:@"1"]) {
                //(@"Invalid reminder dayMask '%@' for weekly reminder!", dayMask);
                return dates;
            }
            
            compStart = [calendar components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond) fromDate:startDate];
            
            compNow = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:now];
            compNow.hour = compStart.hour;
            compNow.minute = compStart.minute;
            compNow.second = compStart.second;
            NSDate* date = [calendar dateFromComponents:compNow];
            if([date compare:startDate] == NSOrderedAscending) {
                // Start date is in the fulture, bump date to start date
                date = startDate;
            }
            
            NSDateComponents *compOneDay = [[NSDateComponents alloc] init];
            compOneDay.day = 1;
            
            do {
                if([date compare:endDate] == NSOrderedDescending){
                    break;
                }

                NSDateComponents* compDateWeekday = [calendar components:NSCalendarUnitWeekday fromDate:date];
                int d = compDateWeekday.weekday - 1;
                if(![[dayMask substringWithRange:NSMakeRange(d, 1)] isEqualToString:@"0"]){
                    [dates addObject:date];
                }
                date = [calendar dateByAddingComponents:compOneDay toDate:date options:0];
            }
            while (dates.count < numDatesMax);
        }
            break;
            
        case CIReminderRecurrenceTypeMonthly:
        {
            compStart = [calendar components:(NSCalendarUnitDay | NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond) fromDate:startDate];
            
            compNow = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth) fromDate:now];
            compNow.day = compStart.day;
            compNow.hour = compStart.hour;
            compNow.minute = compStart.minute;
            compNow.second = compStart.second;
            NSDate* date = [calendar dateFromComponents:compNow];
            if([date compare:startDate] == NSOrderedAscending) {
                // Start date is in the fulture, bump date to start date
                date = startDate;
            }
            
            NSDateComponents *compOneMonth = [[NSDateComponents alloc] init];
            compOneMonth.month = 1;
            
            do {
                if([date compare:endDate] == NSOrderedDescending){
                    break;
                }
                [dates addObject:date];
                date = [calendar dateByAddingComponents:compOneMonth toDate:date options:0];
                
                // If the selected day is the 30th or 31st, it will have been clipped to the last day
                // of the previous month if the that month had fewer days.
                // The code below will reset the day back to the selected day if this month is a longer month.
                NSDateComponents *compDate = [calendar components:NSUIntegerMax fromDate:date];
                if (compDate.day < compStart.day) {
                    switch (compDate.month) {
                        case 2:
                            // February is the shortest month - no action needed
                            break;
                        case 4:
                        case 6:
                        case 9:
                        case 11:
                            // 30 day months
                            if (compStart.day < 31) {
                                compDate.day = compStart.day;
                                date = [calendar dateFromComponents:compDate];
                            }
                            break;
                        default:
                            // 31 day months
                            compDate.day = compStart.day;
                            date = [calendar dateFromComponents:compDate];
                            break;
                    }
                }
            }
            while (dates.count < numDatesMax);
        }
            break;
            
        case CIReminderRecurrenceTypeSingle:
        case CIReminderRecurrenceTypeTraining:
        {
            compStart = [calendar components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond) fromDate:startDate];
            
            compNow = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:now];
            compNow.hour = compStart.hour;
            compNow.minute = compStart.minute;
            compNow.second = compStart.second;
            
            NSDate* firstDate = [calendar dateFromComponents:compNow];
            
            if([firstDate compare:startDate] != NSOrderedDescending){
                [dates addObject:startDate];
            }
        }
            break;
            
        default:
            break;
    }
    
    return dates;
}

- (void) generateHealthSessionWithReminder:(CIReminder*)reminder
{
    [self generateHealthSessionWithReminder:reminder withMOC:[[CIContextManager sharedManager] getContext]];
}

- (void) generateHealthSessionWithReminder:(CIReminder*)reminder withMOC:(NSManagedObjectContext*)moc
{
}

- (void) notifyDataChanged
{
    if ([UIApplication sharedApplication].applicationState == UIApplicationStateActive) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_DATA_UPDATED object:self];
        });
    }
}

# pragma mark - UIApplicationState
- (void) onBecomeActive:(NSNotification*)notification
{
	// None of this seems quite right before activation... need to investigate further.
    //[self tryScheduleRecurrentReminders];
    
    // When become active, notify once so that trigger UI to update.
	if (self.isActivated){
    [self notifyDataChanged];
	}
    
    [self startHouseKeepingTimer];
}

- (void) onEnteredBackground:(NSNotification*)notification
{
    [self stopHouseKeepingTimer];
}

#pragma mark - house keeping timer

- (void) startHouseKeepingTimer
{
    [self stopHouseKeepingTimer];
    _houseKeepingTimer  = [NSTimer scheduledTimerWithTimeInterval:HOUSEKEEPING_TIMER_INTERVAL_SECONDS target:self selector:@selector(onHouseKeepingTimer:) userInfo:nil repeats:YES];
    [_houseKeepingTimer fire];
}

- (void) stopHouseKeepingTimer
{
    if (_houseKeepingTimer) {
        [_houseKeepingTimer invalidate];
        _houseKeepingTimer = nil;
    }
}

- (void) onHouseKeepingTimer:(NSTimer*)timer
{
    if (_isInitialized) {
        [self checkForDueSessionsInSilentPeriod];
	}
}

# pragma mark - Upload ad-hoc measurements

- (void) uploadAdHocMeasurements
{
	/*
	 Initiate an immediate upload of pending AdHoc measurements
	 */
	[self.synchronizationPresenter uploadPendintMeasurements:NULL];
}

#pragma mark - Next Session Reminder

/*
Remove stacked behavior (current): Notifications are "stacked" until the Available HS is completed
Implement non-stacked behavior: User is notified each time a HS becomes due, regardless of whether a HS is already waiting to be completed or not. NOTE: since, regardless of upon which Notification the user acts, only the next available HS is actually available in the App itself - i.e. the HS order doesn't change in the App. Therefore, to avoid confusion in this situation, we should make sure the HS notifications do not include the HS title.
Option to hide Android Notifications appearing in the Status bar (if possible)
Notifications will include a text if hiding status bar is not on.  XXX is whatever they used in config screen:
HS due: Your XXX is now available.
HS due and not started: Remember to start your XXX.
HS started and not completed: Your XXX is not yet completed.
Option to remind user if he has not started the due HS within X minutes of notification – repeat this until started.  The repeat reminder is only for the first overdue HS until it expires or is completed. Then repeat reminder will go to the next one if there is one.
Option to remind user if he has not completed a due HS within X minutes of notification – repeat this until completed
Option to not alert user between start and end time of the day – i.e. 6pm to 9am.

Notes:
1.       In general, remember you are in the background – so user may not activate the app and HS will expire, recurring ones need to be regenerated, etc.
2.       When u receive a push notification for new HS, you need to download in the background and reset your notifications and reminders
3.       There will be only one start reminder at all times – that’s for the next HS due until it’s started or expires
4.       There will be only one completion reminder and you will only create it when a HS is started
5.       User will be notified for all due HS – however, when he click on it from notification center/locked screen you still take them to the first due HS
6.       You need to have internal silent reminder (local notifications) – this will be used:
a.       To handle expired HS – you need to click your reminders/notifications – you need to schedule a local notification for the user for the next HS and set your start reminder, etc.
b.      To handle recurring correctly – i.e. we currently generate 5/7 occurrences per recurring HS and we rely on the sync.  Now this is different.  We can in background and run out of occurrences.
*/

- (void) scheduleReminderNotificationWithSession:(CIHealthSession*)session type:(NSString*)type
{
   // [self scheduleReminderNotification:session.reminderUid type:type startDate:session.startDate expireDate:session.expireDate];
}

// Common function for creating all reminder notifications
- (void) scheduleReminderNotification:(NSString*)reminderUid type:(NSString*)type startDate:(NSDate*)startDate expireDate:(NSDate*)expireDate
{
	NSLog(@"Firedate %@ vs now %@", startDate, [NSDate new]);
	
    UILocalNotification *ln = [[UILocalNotification alloc] init];
    ln.fireDate = startDate;
    ln.timeZone = [NSTimeZone defaultTimeZone];
    ln.soundName = UILocalNotificationDefaultSoundName;
    ln.alertAction = @"View";

    if ([type isEqualToString:REMINDER_TYPE_COMPLETE]) {
        ln.alertBody = [NSString stringWithFormat:NSLocalizedString(@"Please complete your %@.", nil), [CISettings sessionName]];
    }
    else {
        ln.alertBody = [NSString stringWithFormat:NSLocalizedString(@"Your %@ is available.", nil), [CISettings sessionName]];
    }
    
    if (!expireDate) {
        expireDate = [NSDate dateFromString1:@"12/31/9999 00:00:00"];
    }
    
    NSDictionary *userInfo = [NSDictionary dictionaryWithObjectsAndKeys:
                              reminderUid, REMINDER_INFO_KEY_REMINDER_UID,
                              type, REMINDER_INFO_KEY_TYPE,
                              ln.fireDate, REMINDER_INFO_KEY_FIRE_DATE,
                              expireDate, REMINDER_INFO_KEY_EXPIRE_DATE,
                              nil];
    ln.userInfo = userInfo;
    
    NSLog(@"Scheduling reminder: %@", ln.userInfo);
    [[UIApplication sharedApplication] scheduleLocalNotification:ln];
}

// Called when app is started after new install to clear old reminders from previous install
- (void) cancelAllReminderNotifications
{
    NSArray *scheduledNotifications = [UIApplication sharedApplication].scheduledLocalNotifications;
    for (UILocalNotification* n in scheduledNotifications) {
		NSString *type = [n.userInfo objectForKey:REMINDER_INFO_KEY_TYPE];
		if ([type isEqualToString:REMINDER_TYPE_START]) {
			NSLog(@"Refusing to legacy cancel start reminder in cancelAllReminderNotifications");
		} else {
			DLog(@"Canceling notification: %@", n.userInfo);
			[[UIApplication sharedApplication] cancelLocalNotification:n];
		}
    }
}

// Called when session is started or has expired
- (void) cancelReminderNotifications:(NSString*)reminderUid
{
    NSArray *scheduledNotifications = [UIApplication sharedApplication].scheduledLocalNotifications;
    for (UILocalNotification* n in scheduledNotifications) {
        NSString *notificationReminderUid = [n.userInfo objectForKey:REMINDER_INFO_KEY_REMINDER_UID];
        if ([notificationReminderUid isEqualToString:reminderUid]) {
            DLog(@"Canceling notification: %@", n.userInfo);
            [[UIApplication sharedApplication] cancelLocalNotification:n];
        }
    }
}

- (void) checkForDueSessionsInSilentPeriod
{
	if([CISettings isSilentPeriodNow])
	{
		CIHealthSessionManager* sessionManager = [CIHealthSessionManager sharedManager];
		
		[sessionManager getNextAvailableHealthSession:
		 ^(CIHealthSession* session)
		 {
			 if(session)
				 [self notifyDataChanged];
			 else
			 {
				 /*
				  Try to generate a session...
				  */
				 [sessionManager updateCalendarEventOccurrences:
				  ^(NSArray<CICalendarEventOccurrence*>* occurrences)
				 {
					 CIHealthSession* session = occurrences.firstObject.healthSessions.firstObject;
					 if(session)
						 [self notifyDataChanged];
				 }];
			 }
		 }];
	}
}

- (void) cancelCompletionReminderNotification
{
    [self cancelReminderNotification:REMINDER_TYPE_COMPLETE];
}

- (void) cancelReminderNotification:(NSString*)type
{
    // Cancel all notifications of given type
    NSArray *scheduledNotifications = [UIApplication sharedApplication].scheduledLocalNotifications;
    for (UILocalNotification* n in scheduledNotifications) {
        NSString *notificationType = [n.userInfo objectForKey:REMINDER_INFO_KEY_TYPE];
		if ([notificationType isEqualToString:REMINDER_TYPE_START]) {
			NSLog(@"JRTEST Refusing to legacy cancel start reminder 4");
		} else if ([notificationType isEqualToString:type]) {
            DLog(@"Canceling notification: %@", n.userInfo);
            [[UIApplication sharedApplication] cancelLocalNotification:n];
        }
    }
}

- (void) dumpReminderSettingsAndNotifications
{
#ifdef DEBUG
    int notificationFlags = [CISettings notificationFlags];
    DLog(@"Start reminders: %@ (%@ mins)   Completion reminders: %@ (%@ mins)",
         ((notificationFlags & CINotificationFlagsStartReminder) != 0) ? @"Yes" : @"No",
         [CISettings startReminderInterval],
         ((notificationFlags & CINotificationFlagsCompletionReminder) != 0) ? @"Yes" : @"No",
         [CISettings completionReminderInterval]);
    DLog(@"Silent Period: %@ (%@ to %@)",
         ((notificationFlags & CINotificationFlagsSilentPeriod) != 0) ? @"Yes" : @"No",
         [CISettings silentPeriodStart],
         [CISettings silentPeriodEnd]);
    NSDate *now = [NSDate date];
    DLog(@"Silent Period is in effect now: %@ (%@)", [CISettings isSilentPeriod:now] ? @"Yes" : @"No", now);
    NSArray *scheduledNotifications = [UIApplication sharedApplication].scheduledLocalNotifications;
    for (UILocalNotification* n in scheduledNotifications) {
        NSString *notificationType = [n.userInfo objectForKey:REMINDER_INFO_KEY_TYPE];
        DLog(@" %@ - %@", notificationType, n.fireDate);
    }
#endif
}

#pragma ClientSync3.SetMachineConnectionType

- (void) setMachineConnectionType:(CIConnectionType)connectionType withStatus:(CISyncStatusType)status withCompletion:(void (^)(BOOL, NSError *))completion
{
    CIConnectionInfo* info = [self getConnectionInfo];
    
    [self setMachineConnectionTypeWithInfo:info connectionType:connectionType version:MACHINE_SOFTWARE_VERSION andStatus:status withCompletion:completion];
}

- (void) setMachineConnectionType:(CIConnectionType)connectionType withStatus:(CISyncStatusType)status withInfo:(CIConnectionInfo*)info withCompletion:(void (^)(BOOL, NSError *))completion
{
    [self setMachineConnectionTypeWithInfo:info connectionType:connectionType version:MACHINE_SOFTWARE_VERSION andStatus:status withCompletion:completion];
}

- (void) setMachineConnectionTypeWithInfo:(CIConnectionInfo*)info connectionType:(CIConnectionType)connectionType version:(NSString*)version andStatus:(CISyncStatusType)status withCompletion:(void (^)(BOOL, NSError *))completion
{
    if (_settingConnectionType) {
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(YES, nil);
            });
        }
        return;
    }
    
    _settingConnectionType = YES;
}

#pragma mark Save Measurements

- (CIMeasurementAppErrorCodeType) handleAppDataReceived:(NSDictionary* _Nonnull)dictData
						treatAsHealthSessionMeasurement:(BOOL* _Nonnull)treatAsHSMeasurement
											measurement:(CIMeasurement* _Nullable __autoreleasing* _Nullable)measurementPtr
{
    CIMeasurement *measurement;

	DLog(@"%@", dictData);

    NSArray* data = dictData[@"key"];
	BOOL glookoIsUsed = [dictData[@"glookoIsUsed"] boolValue];

	/*
	 Now 'data' contains array of key-value pairs separated by '='
	 */
    BOOL success = NO;
    CIMeasurementAppErrorCodeType errorCode = CIMeasurementAppErrorCodeNone;
    NSString *jsonMeasurement;
    NSString *jsonDevice;
    
    for (NSString *s in data)
	{
        if(s.length > 0)
		{
            NSArray *paramAndValue = [s componentsSeparatedByString:@"="];
            if (paramAndValue.count > 1)
			{
                NSString *param = [[paramAndValue objectAtIndex:0] lowercaseString];
                NSString *value = [paramAndValue objectAtIndex:1];
                
                if ([param isEqualToString:@"success"])
					success = [value isEqualToString:@"true"] ? YES : [value isEqualToString:@"false"] ? NO : [value intValue];
                else if ([param isEqualToString:@"measurement"])
                    jsonMeasurement = value;
                else if ([param isEqualToString:@"device"])
                    jsonDevice = value;
                else if ([param isEqualToString:@"error"])
                    errorCode = [value intValue];
            }
        }
    }
    
    if(success && jsonMeasurement)
	{
        NSData *dataMeasurement = [jsonMeasurement dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary *dictMeasurement = [NSJSONSerialization JSONObjectWithData:dataMeasurement options:0 error:nil];
        NSData *dataDevice = [jsonDevice dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary *dictDevice = [NSJSONSerialization JSONObjectWithData:dataDevice options:0 error:nil];
		NSDictionary* deviceRawDictionary = @{@"measurement" : dictMeasurement, @"device" : dictDevice};
		NSData* deviceRawData = [NSJSONSerialization dataWithJSONObject:deviceRawDictionary options:0 error:nil];

		measurement = [self saveAppMeasurement:dictMeasurement
								 andDeviceInfo:dataDevice
								 deviceRawData:deviceRawData
			   treatAsHealthSessionMeasurement:treatAsHSMeasurement];
		
		if (measurementPtr) {
			*measurementPtr = measurement;
		}
		
		/*
		 If a new measurement is created and glooko was used to retrieve the data, store the measurement's UUID
		 */
		if(measurement && glookoIsUsed)
		{
			NSString* UUID = measurement.uid;
			if(UUID)
				[CISettings setLatestGlookoMeasurement:UUID];
		}

		BOOL treatedAsAdHocMeasurement = !(*treatAsHSMeasurement);
        if (treatedAsAdHocMeasurement) {
            [self uploadAdHocMeasurements];
        }
    }
    else{
        
    }
    
    return errorCode;
}

- (CIMeasurement*) saveAppMeasurement:(NSDictionary* _Nonnull)dictMeasurement
						andDeviceInfo:(NSData* _Nullable)deviceInfo
						deviceRawData:(NSData* _Nullable)deviceRawData
	  treatAsHealthSessionMeasurement:(BOOL* _Nonnull)treatAsHSMeasurement
{
    CIMeasurement *measurement;
	
    @try
	{
        NSString *measType;
        NSArray *dictMeasurementArray = nil;
        @try {
            measType = [[dictMeasurement objectForKey:@"MeasureType"] uppercaseString];
        } @catch (NSException *exception) {
            dictMeasurementArray = (NSArray*)dictMeasurement;
            measType = [[dictMeasurementArray[0] objectForKey:@"MeasureType"] uppercaseString];
        }

        if ([measType isEqualToString:@"HS"])
		{
            double weight = [[dictMeasurement objectForKey:@"Weight"] doubleValue];
            // Convert from kilograms to pounds.
            //weight *= 2.204; // Using 2.204 instead of 2.20462. This seems to be what the iHealth app is using. Otherwise the weight displayed
            NSInteger value = (NSInteger)((weight*10.0+0.00005)*220462) / 100000;
            NSString* strWeightLbs = [NSString stringWithFormat:@"%d.%d", (value/10), abs(value%10)];
            // for pounds in HH will not match what the scale reads.
            NSDate *dateCaptured = [self dateFromMeasurementDictionary:dictMeasurement];
            DLog(@"Uploading weight: %@ (dateCaptured: %@)", strWeightLbs, dateCaptured);
			measurement = [self saveMeasurement:CIMeasurementTypeWeight
								   dateCaptured:dateCaptured
										 value1:[strWeightLbs doubleValue]
										 value2:0.0
										 value3:0.0
                                         value4:0.0
				treatAsHealthSessionMeasurement:treatAsHSMeasurement
									manualEntry:NO
									 deviceInfo:deviceInfo
								  deviceRawData:deviceRawData
										   UUID:[NSUUID UUID].UUIDString];
        }
        else if ([measType isEqualToString:@"BP"])
		{
            double systolic = [[dictMeasurement objectForKey:@"Systolic"] doubleValue];
            double diastolic = [[dictMeasurement objectForKey:@"Diastolic"] doubleValue];
            double pulse = [[dictMeasurement objectForKey:@"HR"] doubleValue];
            NSDate *dateCaptured = [self dateFromMeasurementDictionary:dictMeasurement];
            DLog(@"Uploading systolic: %g, diastolic: %g, pulse: %g (dateCaptured: %@)", systolic, diastolic, pulse, dateCaptured);
			measurement = [self saveMeasurement:CIMeasurementTypeBloodPressure
								   dateCaptured:dateCaptured
										 value1:systolic
										 value2:diastolic
										 value3:pulse
                                         value4:0.0
				treatAsHealthSessionMeasurement:treatAsHSMeasurement
									manualEntry:NO
									 deviceInfo:deviceInfo
								  deviceRawData:deviceRawData
										   UUID:[NSUUID UUID].UUIDString];
        }
        else if ([measType isEqualToString:@"BG"])
		{
			/*
			 Extract measurement data
			 */
			NSDictionary* measurementData;
            NSArray *bgDataArray = nil;
            if(nil != dictMeasurementArray){
                bgDataArray = [dictMeasurementArray[0] objectForKey:@"BGDataArray"];
            } else{
                bgDataArray = [dictMeasurement objectForKey:@"BGDataArray"];
            }
            if (bgDataArray)
			{
				/*
				 The legacy format
				 */
				measurementData = bgDataArray.firstObject;
			}
            else
			{
                if(nil != dictMeasurementArray){
				/*
				 The modern format
				 */
                NSSortDescriptor * byDateDescriptor = [[NSSortDescriptor alloc] initWithKey:@"MeasureDate" ascending:NO];
                NSSortDescriptor * byTimeDescriptor = [[NSSortDescriptor alloc] initWithKey:@"MeasureTime" ascending:NO];
                NSArray * sortDescriptors = [NSArray arrayWithObjects:byDateDescriptor,byTimeDescriptor,nil];
                NSArray * sortedArray = [dictMeasurementArray sortedArrayUsingDescriptors:sortDescriptors];
				measurementData = sortedArray[0];
                } else{
                    measurementData = dictMeasurement;
                }
			}
			
			double bgValue = [[measurementData objectForKey:@"BGValue"] doubleValue];
			NSDate *dateCaptured = [self dateFromMeasurementDictionary:measurementData];
			
			id UUIDValue = [measurementData objectForKey:@"Guid"];
			
			NSString* UUID = nil;
			if([UUIDValue isKindOfClass:[NSString class]])
				UUID = (NSString*)UUIDValue;
			if(UUID.length == 0)
				UUID = [NSUUID UUID].UUIDString;
			
			measurement = [self saveMeasurement:CIMeasurementTypeBloodSugar
								   dateCaptured:dateCaptured
										 value1:bgValue
										 value2:0.0
										 value3:0.0
										 value4:0.0
				treatAsHealthSessionMeasurement:treatAsHSMeasurement
									manualEntry:NO
									 deviceInfo:deviceInfo
								  deviceRawData:deviceRawData
										   UUID:UUID];
        }
        else if ([measType isEqualToString:@"PO"])
		{
            double spo2 = [[dictMeasurement objectForKey:@"SPo2"] doubleValue];
            double pulse = [[dictMeasurement objectForKey:@"HeartRate"] doubleValue];
            NSDate *dateCaptured = [self dateFromMeasurementDictionary:dictMeasurement];
            DLog(@"Uploading spo2: %g, pulse: %G", spo2, pulse);
			measurement = [self saveMeasurement:CIMeasurementTypeOxygen
								   dateCaptured:dateCaptured
										 value1:spo2
										 value2:pulse
										 value3:0.0
                                         value4:0.0
				treatAsHealthSessionMeasurement:treatAsHSMeasurement
									manualEntry:NO
									 deviceInfo:deviceInfo
								  deviceRawData:deviceRawData
										   UUID:[NSUUID UUID].UUIDString];
        }
		else if([measType isEqualToString:@"BTM"])
		{
			/*
			 Handle iHealth Thermometer data
			 */
			double temperature = [dictMeasurement[@"BTM"] doubleValue];
			NSDate* capturedDate = [self dateFromMeasurementDictionary:dictMeasurement];

			measurement = [self saveMeasurement:CIMeasurementTypeTemperature
								   dateCaptured:capturedDate
										 value1:temperature
										 value2:0.0
										 value3:0.0
                                         value4:0.0
				treatAsHealthSessionMeasurement:treatAsHSMeasurement
									manualEntry:NO
									 deviceInfo:deviceInfo
								  deviceRawData:deviceRawData
										   UUID:[NSUUID UUID].UUIDString];
		}
        else if ([measType isEqualToString:@"AM"])
        {
            NSArray *stepDataArray = [dictMeasurement objectForKey:@"DataArray"];
            if (stepDataArray) {
                for (NSDictionary *dictData in stepDataArray) {
					
					DLog(@"dictData: %@", dictData);
					
					int stepValue = [[dictData objectForKey:@"StepValue"] doubleValue];
                    NSDate *dateCaptured = [self dateFromMeasurementDictionary:dictData];
					
					DLog(@"Uploading stepValue: %i (dateCaptured: %@)", stepValue, dateCaptured);
					
                    measurement = [self saveMeasurement:CIMeasurementTypePedometer
                                           dateCaptured:dateCaptured
                                                 value1:stepValue
                                                 value2:0.0
                                                 value3:0.0
                                                 value4:0.0
						treatAsHealthSessionMeasurement:treatAsHSMeasurement
                                            manualEntry:NO
                                             deviceInfo:deviceInfo
                                          deviceRawData:deviceRawData
												   UUID:[NSUUID UUID].UUIDString];
                }
            }
            else
            {
                //(@"BGDataArray not found in measurement: %@", dictMeasurement);
            }
        }
    }
    @catch (NSException *exception)
	{
        [Flurry logError:@"saveAppMeasurement" message:@"Exception" exception:exception];
    }
    
    return measurement;
}

- (NSDate*) dateFromMeasurementDictionary:(NSDictionary*)dict
{
	static NSDateFormatter* iHealthDateFormatter;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		
		iHealthDateFormatter = [[NSDateFormatter alloc] init];
		[iHealthDateFormatter setTimeZone:[NSTimeZone localTimeZone]];
		[iHealthDateFormatter setDateFormat:@"dd/MM/yy HH:mm:ss"];
	});

    NSString* date = [NSString stringWithFormat:@"%@ %@", [dict objectForKey:@"MeasureDate"], [dict objectForKey:@"MeasureTime"]];
    return [iHealthDateFormatter dateFromString:date];
}

- (CIMeasurement*) saveMeasurement:(CIMeasurementType)type
					  dateCaptured:(NSDate*)dateCaptured
							value1:(double)value1
							value2:(double)value2
							value3:(double)value3
                            value4:(double)value4
				 peakFlowAutomated:(BOOL)peakFlowAutomatedMeasurement
				pendingAdHocUpload:(BOOL)pendingAdHocUpload
{
	BOOL isHealthSessionMeasurement = !pendingAdHocUpload;
	
	return [self saveMeasurement:type
					dateCaptured:dateCaptured
						  value1:value1
						  value2:value2
						  value3:value3
                          value4:value4
 treatAsHealthSessionMeasurement:&isHealthSessionMeasurement
					 manualEntry:(peakFlowAutomatedMeasurement ? NO : YES)
					  deviceInfo:nil
				   deviceRawData:nil
							UUID:[NSUUID UUID].UUIDString];
}

- (CIMeasurement*) saveWeightDeviceMeasurement:(double)weightValue
                                  dateCaptured:(NSDate*)dateCaptured
                             isfromhealthsession:(BOOL)fromHS;
{
    //BOOL treatAsHS = NO;
    BOOL treatAsHealthSession = fromHS;

    return [self saveMeasurement:CIMeasurementTypeWeight
                    dateCaptured:dateCaptured
                          value1:weightValue
                          value2:0.0
                          value3:0.0
                          value4:0.0
 treatAsHealthSessionMeasurement:&treatAsHealthSession
                     manualEntry:NO
                      deviceInfo:nil
                   deviceRawData:nil
                            UUID:[NSUUID UUID].UUIDString];
}

-(CIMeasurement *_Nonnull)SavePulseOxMeasurment:(CIMeasurementType)type dateCaptured:(NSDate *)date value1:(double)value1 value2:(double)value2 value3:(double)value3 isHealthSession:(BOOL)treatAsHS manualEntry:(BOOL)isManualEntry UUID:(NSString *)UUID
{
    BOOL treatAsHealthSession = treatAsHS;

    return [self saveMeasurement:CIMeasurementTypeOxygen
                    dateCaptured:date
                          value1:value1
                          value2:value2
                          value3:value3
                          value4:0.0
 treatAsHealthSessionMeasurement:&treatAsHealthSession
                     manualEntry:NO
                      deviceInfo:nil
                   deviceRawData:nil
                            UUID:[NSUUID UUID].UUIDString];
}


- (CIMeasurement*) saveMeasurement:(CIMeasurementType)type
					  dateCaptured:(NSDate*)dateCaptured
							value1:(double)value1
							value2:(double)value2
							value3:(double)value3
                            value4:(double)value4
   treatAsHealthSessionMeasurement:(BOOL* _Nonnull)treatAsHSMeasurement
					   manualEntry:(BOOL)manualEntry
						deviceInfo:(NSData*)deviceInfo
					 deviceRawData:(NSData*)deviceRawData
							  UUID:(NSString*)measurementID
{
	/*
	 Check if we already have a measurement with the same UUID
	 */
	if([self getMeasurementByUid:measurementID])
		return nil;
	
    if(!manualEntry)
	{
		// May-04-2015 - Fix for issue of duplicate measurements bieng saved locally.
		// Check to see if a measurement of same type was already saved at this time (UTC) +/- 10 seconds.
		if([self getMeasurementByType:type dateCapturedUtc:dateCaptured])
			return nil;
		
		/*
		 Check if we already have a later measurement of the same type. In that case, treat our storing measurement as ad-hoc
		 */
		if([self getMostRecentMeasurementByType:type afterDate:dateCaptured])
			*treatAsHSMeasurement = NO;
    }
    
    [MagicalRecord saveWithBlockAndWait:^(NSManagedObjectContext *localContext) {
        
        NSManagedObjectContext * moc = localContext;
		
		// Create the measurement
		CIMeasurement* measurement = [self addNew:ENTITY_MEASUREMENT withMOC:moc];
    
        measurement.uid = measurementID;
		measurement.type = [NSNumber numberWithInteger:type];
		
		measurement.dateCaptured = dateCaptured;
		
		NSString* timeZone = NSTimeZone.localTimeZone.name;
		measurement.captureTimeZone = timeZone;
		
		CIConnectionInfo* connectionInfo = [self getConnectionInfo];
		Status status = connectionInfo.patient.status.unsignedShortValue;
		ProcessingType processingType;
		switch(status)
		{
			case StatusTraining:
				processingType = ProcessingTypeTesting;
				break;
			
			case StatusActive:
				processingType = ProcessingTypeProduction;
				break;

			default:
				processingType = ProcessingTypeNone;
				break;
		}
		measurement.processingType = @(processingType);

		measurement.deviceInfo = deviceInfo;
		measurement.deviceRawData = deviceRawData;

		BOOL adHoc = !(*treatAsHSMeasurement);
		measurement.pendingPost = @(adHoc);

		measurement.manualEntry = [NSNumber numberWithBool:manualEntry];
		
		// Create the values
		switch (type) {
			case CIMeasurementTypeWeight:
			{
				CIMeasurementValue* weightValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
				weightValue.measurement = measurement;
				weightValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeWeight];
				weightValue.value = [NSNumber numberWithDouble:value1];
				weightValue.unit = UOM_LBS;
				
				break;
			}
            
			case CIMeasurementTypeBloodPressure:
            {
                CIMeasurementValue* systolicValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
                systolicValue.measurement = measurement;
                systolicValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeSystolic];
                systolicValue.value = [NSNumber numberWithDouble:value1];
                systolicValue.unit = UOM_MMHG;
                
                CIMeasurementValue* diastolicValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
                diastolicValue.measurement = measurement;
                diastolicValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeDiastolic];
                diastolicValue.value = [NSNumber numberWithDouble:value2];
                diastolicValue.unit = UOM_MMHG;
                
                // WCJ - removed fix for hhm-644 that caused other issues
                if (value3 <= 0) {
                    CIMeasurementValue* pulseValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
                    pulseValue.measurement = measurement;
                    pulseValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypePulse];
                    pulseValue.value = [NSNumber numberWithDouble:-9999.99];
                    pulseValue.unit = UOM_BPM;
                    
                }
                
                // Pulse input is optional
                if (value3 >= MIN_BPM) {
                    CIMeasurementValue* pulseValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
                    pulseValue.measurement = measurement;
                    pulseValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypePulse];
                    pulseValue.value = [NSNumber numberWithDouble:value3];
                    pulseValue.unit = UOM_BPM;
                }
            }
				break;
				
			case CIMeasurementTypeBloodSugar:
			{
				CIMeasurementValue* mgdlValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
				mgdlValue.measurement = measurement;
				mgdlValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeGlucose];
				mgdlValue.value = [NSNumber numberWithDouble:value1];
				mgdlValue.unit = UOM_MGDL;
			}
				break;
				
			case CIMeasurementTypeOxygen:
			{
				CIMeasurementValue* oxValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
				oxValue.measurement = measurement;
				oxValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeOxygen];
				oxValue.value = [NSNumber numberWithDouble:value1];
				oxValue.unit = UOM_PCT;
				
                if (value2 <= 0) {
                    CIMeasurementValue* pulseValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
                    pulseValue.measurement = measurement;
                    pulseValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypePulse];
                    pulseValue.value = [NSNumber numberWithDouble:-9999.99];
                    pulseValue.unit = UOM_BPM;
                }
                
				// Pulse input is optional
				if (value2 >= MIN_BPM) {
					CIMeasurementValue* pulseValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					pulseValue.measurement = measurement;
					pulseValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypePulse];
					pulseValue.value = [NSNumber numberWithDouble:value2];
					pulseValue.unit = UOM_BPM;
				}
			}
				break;
				
			case CIMeasurementTypeTemperature:
			{
				CIMeasurementValue* tempValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
				tempValue.measurement = measurement;
				tempValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeTemperature];
				tempValue.value = [NSNumber numberWithDouble:value1];
				tempValue.unit = UOM_DEGF;
			}
				break;

			case CIMeasurementTypePeakFlow:
			{
				
//				if(value1 > 0){
					CIMeasurementValue* pefValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					pefValue.measurement = measurement;
					pefValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypePeakExp];
					pefValue.value = [NSNumber numberWithDouble:value1];
					pefValue.unit = UOM_LMIN;
//                }
				
//				if(value2 > 0){
					CIMeasurementValue* fevValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					fevValue.measurement = measurement;
					fevValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeForcedExp];
					fevValue.value = [NSNumber numberWithDouble:value2];
					fevValue.unit = UOM_FEV;
//				}
				
//				if (value3 > 0) {
					
					CIMeasurementValue* fvcValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					fvcValue.measurement = measurement;
					fvcValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeForcedVitalCap];
					fvcValue.value = [NSNumber numberWithDouble:value3];
					fvcValue.unit = UOM_FVC;
					
//				}
				
//				if (value4 > 0){
					CIMeasurementValue* ratioValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					ratioValue.measurement = measurement;
					ratioValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeFEV1Ratio];
					ratioValue.value = [NSNumber numberWithDouble:value4];
					ratioValue.unit = UOM_FEV1_FCC_Ratio;
//				}
			}
				break;
				
			case CIMeasurementTypePedometer:
			{
				if (value1 > 0){
					CIMeasurementValue* walkValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					walkValue.measurement = measurement;
					walkValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeWalkingSteps];
					walkValue.value = [NSNumber numberWithDouble:value1];
					walkValue.unit = UOM_WALK_STEPS;
				}
				
				if (value2 > 0){
					CIMeasurementValue* runValue = [self addNew:ENTITY_MEASUREMENT_VALUE withMOC:moc];
					runValue.measurement = measurement;
					runValue.typeId = [NSNumber numberWithInt:CIMeasurementValueTypeRunningSteps];
					runValue.value = [NSNumber numberWithDouble:value2];
					runValue.unit = UOM_RUN_STEPS;
				}
			
			}
				break;
				
			default:
				break;
		}
	}];

    return [CIMeasurement MR_findFirstByAttribute:@"uid" withValue:measurementID];
}

-(CIMeasurement *_Nonnull)SaveBpMeasurmentFromAnDdevice:(CIMeasurementType)type valuedict:(NSDictionary *)valuesdictionary fromHealthSession:(BOOL)treatAsHS;
{
    
    BOOL treatAsHealthSession = treatAsHS;
    
    double systolic = [[valuesdictionary objectForKey:@"systolic"] doubleValue];
    double diastolic = [[valuesdictionary objectForKey:@"diastolic"] doubleValue];
    double pulse = [[valuesdictionary objectForKey:@"pulse"] doubleValue];
    DLog(@"Uploading systolic: %g, diastolic: %g, pulse: %g ", systolic, diastolic, pulse);
    CIMeasurement *measurement = [self saveMeasurement:CIMeasurementTypeBloodPressure
                                          dateCaptured:[NSDate date]
                                                value1:systolic
                                                value2:diastolic
                                                value3:pulse
                                                value4:0.0
                       treatAsHealthSessionMeasurement:&treatAsHealthSession
                                           manualEntry:NO
                                            deviceInfo:nil
                                         deviceRawData:nil
                                                  UUID:[NSUUID UUID].UUIDString];
    
    return measurement;
    
}



#pragma General fetch helper functions

// Create a new record for given table
- (id)addNew:(NSString*)tableName withMOC:(NSManagedObjectContext*)moc
{
    return [NSEntityDescription insertNewObjectForEntityForName:tableName inManagedObjectContext:moc];
}

// Return the first result for query
- (id)performFetchTop1:(NSString*)tableName withPredicate:(NSPredicate*)predicate withSorts:(NSArray*)sorts
{
    return [self performFetchTop1:tableName withPredicate:predicate withSorts:sorts withMOC:[NSManagedObjectContext MR_defaultContext]];
}

- (id)performFetchTop1:(NSString*)tableName withPredicate:(NSPredicate*)predicate withSorts:(NSArray*)sorts withMOC:(NSManagedObjectContext*)moc
{
    NSArray *items = [self performFetch:tableName atOffset:0 maxRows:1 withPredicate:predicate withSorts:sorts withMOC:moc];
    if (items.count) {
        return [items firstObject];
    }
    return nil;
}

// Fetch all records from the database with given criteria
- (NSArray*)performFetch:(NSString*)tableName withPredicate:(NSPredicate*)predicate withSorts:(NSArray*)sorts
{
    return [self performFetch:tableName atOffset:0 maxRows:0 withPredicate:predicate withSorts:sorts withMOC:[NSManagedObjectContext MR_defaultContext]];
}

- (NSArray*)performFetch:(NSString*)tableName withPredicate:(NSPredicate*)predicate withSorts:(NSArray*)sorts withMOC:(NSManagedObjectContext*)moc
{
    return [self performFetch:tableName atOffset:0 maxRows:0 withPredicate:predicate withSorts:sorts withMOC:moc];
}

// Fetch all records from the database with given criteria with given offet and row count with retry
- (NSArray*)performFetch:(NSString*)tableName atOffset:(int)offset maxRows:(int)maxRows
           withPredicate:(NSPredicate*)predicate withSorts:(NSArray*)sorts withMOC:(NSManagedObjectContext*)moc
{
    NSArray *results = nil;
    for (int i = 0; i < 3; i++) {
        @try {
            results = [self performFetchInt:tableName atOffset:offset maxRows:maxRows withPredicate:predicate withSorts:sorts withMOC:moc];
            break;
        }
        @catch (NSException *exception) {
            //(@"Exception: %@", exception);
            //(@"Stack Trace: %@", [exception callStackSymbols]);
        }
        @finally {
        }
    }
    return results;
}

// Fetch all records from the database with given criteria with given offet and row count
- (NSArray*)performFetchInt:(NSString*)tableName atOffset:(int)offset maxRows:(int)maxRows
              withPredicate:(NSPredicate*)predicate withSorts:(NSArray*)sorts withMOC:(NSManagedObjectContext*)moc
{
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName:tableName
                                              inManagedObjectContext:moc];
    [fetchRequest setEntity:entity];
    [fetchRequest setFetchOffset:offset];
    [fetchRequest setFetchLimit:maxRows];
    
    if (predicate) {
        [fetchRequest setPredicate:predicate];
    }
    
    if (sorts) {
        [fetchRequest setSortDescriptors:sorts];
    }
    
    NSError *error;
    NSArray *fetchedObjects = [moc executeFetchRequest:fetchRequest error:&error];
    LogError(error);
    return fetchedObjects;
}

@end
