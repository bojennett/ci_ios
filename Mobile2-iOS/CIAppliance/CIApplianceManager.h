//
//  CIApplianceManager.h
//  CIAppliance
//
//  Created by Di Chen on 9/11/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>


@class ActivationInteractor;
@class ConfigurationInteractor;
@class HomePresenter;
@class VitalsInteractor;

@class SynchronizationPresenter;
@class DecommissionPresenter;

@class Patient;
@class CIMeasurement;
@class CIReminder;
@class CIThreshold;


typedef NS_ENUM(NSInteger, CISynchronizationEvent)
{
    CISynchronizationEventFull = 0,
    CISynchronizationEventDeviceSettings,
    CISynchronizationEventPatientData,
    CISynchronizationEventPatientCalendar,
    CISynchronizationEventPatientThreshold
};


@interface CIApplianceManager : NSObject

@property (nonatomic, strong) NSDate* _Nullable birthdate;

@property (nonatomic, readonly) BOOL isActivated;
@property (nonatomic, assign) BOOL isInitialized;
@property (nonatomic, assign) BOOL tryDownloadReminders;

@property(nonatomic, readonly) BOOL isDecommissioning;

@property(nonatomic, strong, readonly, nonnull) ActivationInteractor* activationInteractor;
@property(nonatomic, strong, readonly, nonnull) ConfigurationInteractor* configurationInteractor;
@property(nonatomic, strong, readonly, nonnull) VitalsInteractor* vitalsInteractor;

@property(nonatomic, strong, readonly, nonnull) HomePresenter* homePresenter;
@property(nonatomic, strong, readonly, nonnull) SynchronizationPresenter* synchronizationPresenter;
@property(nonatomic, strong, readonly, nonnull) DecommissionPresenter* decommissionPresenter;

- (CIConnectionInfo* _Nonnull) getConnectionInfo;

- (void) handleApplicationBecomeActive;
- (void) performSynchronizationForEvent:(CISynchronizationEvent)synchronizationEvent
						 withCompletion:(void (^ _Nonnull)(UIBackgroundFetchResult))completion;
- (void) handleDecommissionUploadingPendingItems:(BOOL)uploadPendingItems completion:(void(^_Nullable)(BOOL success))completion;

- (void) applyPatient:(Patient* _Nonnull)patient;

- (void) applyActivationCode:(NSString* _Nonnull)activationCode withCompletion:(void(^_Nonnull)())handler;
- (NSString* _Nullable) appliedActivationCode;

- (void) activateDeviceWithCompletion:(void(^_Nonnull)(BOOL success, NSError* _Nullable error))completion;

- (void) refreshThresholds; // Remove me, just short term route for updating thresholds.

- (id _Nullable) getMostRecentMeasurementByType:(CIMeasurementType)type afterDate:(NSDate* _Nullable)afterDate;

- (id _Nullable) getMostRecentMeasurementByType:(CIMeasurementType)type;

- (CIMeasurement* _Nullable) getMeasurementByUid:(NSString* _Nonnull)measurementUid;

- (CIReminder* _Nullable) getReminderById:(NSString* _Nonnull)uid;

- (void) uploadAdHocMeasurements;

- (void) cancelReminderNotifications:(NSString* _Nonnull)reminderUid;
- (void) cancelAllReminderNotifications;
- (void) cancelCompletionReminderNotification;
//- (void) syncGetPatientDataNow;

- (CIThreshold* _Nullable) getThresholdByFieldType:(NSNumber* _Nonnull)fieldType;
- (CIThreshold* _Nullable) getThresholdByThresholdId:(NSString* _Nonnull)thresholdId;

- (void) showHomeScreen;
- (void) addCaringNote:(NSString* _Nonnull)caringNote;

- (NSFetchedResultsController* _Nonnull) measurementFetchedResultsControllerByType:(CIMeasurementType)type;

//- (NSFetchedResultsController* _Nonnull) healthSessionFetchedResultsController;

//- (void) createFakeData;
//- (void) clearData;

//- (void) markSubmittedWithReminderUid:(NSString* _Nonnull)reminderUid;

+ (NSString* _Nonnull) stringDecodedByRemovingInvalidCharacters:(NSString* _Nonnull)string;
+ (NSData* _Nonnull) dataDecodedByRemovingInvalidCharacters:(NSData* _Nonnull)data;

- (CIMeasurementAppErrorCodeType) handleAppDataReceived:(NSDictionary* _Nonnull)dictData
                        treatAsHealthSessionMeasurement:(BOOL* _Nonnull)treatAsHSMeasurement
                                            measurement:(CIMeasurement* _Nullable __autoreleasing* _Nullable)measurementPtr;

/**
 Use "peakFlowAutomated" set to "YES" when the measurement is taken by the PeakFlow Measurements module (there's no real device to take them, still be treat such measurements as "automated")
 */
- (CIMeasurement* _Nonnull) saveMeasurement:(CIMeasurementType)type
                               dateCaptured:(NSDate* _Nullable)dateCaptured
                                     value1:(double)value1
                                     value2:(double)value2
                                     value3:(double)value3
                                     value4:(double)value4
                          peakFlowAutomated:(BOOL)peakFlowAutomatedMeasurement
                         pendingAdHocUpload:(BOOL)pendingUpload;

- (id)addNew:(NSString*)tableName withMOC:(NSManagedObjectContext*)moc;

- (CIMeasurement*) saveWeightDeviceMeasurement:(double)weightValue
                                  dateCaptured:(NSDate*)dateCaptured
                           isfromhealthsession:(BOOL)fromHS;

-(CIMeasurement *_Nonnull)SaveBpMeasurmentFromAnDdevice:(CIMeasurementType)type valuedict:(NSDictionary *)valuesdictionary fromHealthSession:(BOOL)treatAsHS;

-(CIMeasurement *_Nonnull)SavePulseOxMeasurment:(CIMeasurementType)type dateCaptured:(NSDate *)date value1:(double)value1 value2:(double)value2 value3:(double)value3 isHealthSession:(BOOL)treatAsHS manualEntry:(BOOL)isManualEntry UUID:(NSString *)UUID;


-(void) showHomeScreenWithactivation;

// WCJ HHM659
-(BOOL) isReadyForSession;

@end
