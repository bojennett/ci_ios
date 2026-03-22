//
//  CIAppDelegate.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Constants.h"


typedef void (^CIPasscodeEnteredCompletionBlock)(BOOL success);


@class CIApplianceManager;
@class CIManualMeasurement;



@interface CIAppDelegate : UIResponder <UIApplicationDelegate, NSXMLParserDelegate>

+ (CIAppDelegate* _Nonnull)sharedDelegate;
@property (strong, nonatomic, nonnull) UIWindow *window;
@property (strong, nonatomic, nonnull) CIApplianceManager* applianceManager;
//@property (strong, nonatomic) NSDate* currentSessionStartDate;
@property (assign, nonatomic) BOOL isConnectionAvailable;
@property (nonatomic, assign) BOOL isUsingSingleAppMode;
@property (nonatomic, assign) BOOL isReconfigurationMode;
@property (nonatomic, assign) BOOL homeScreenHasAppeared;
@property (nonatomic , strong) CIManualMeasurement *cancelledmeasurement;


- (void) showMainView;
- (void) showMainViewWithPasscodeCheck;
- (void) showActivationView;
- (void) returnToMainView;
- (BOOL) tryLaunchMeasurementAppWithType:(CIMeasurementType)type;
- (void) showMainViewWithActivation;

//- (void) checkAndLaunchReachability;
//- (void) checkAndLaunchReachability:(BOOL)checkAnyway;
//- (void) launchActivationHostReachability;
- (void) tryStartHealthSession:(void(^_Nonnull)(void))completion;
- (void) showMainViewWithActivation;
//- (void) startHealthSessionByReminderUid:(NSString *)reminderUid navigationController:(UINavigationController*)navigationController;
- (void) activateGuidedAccess:(BOOL)state;
- (BOOL) promptForConfigrationPasscodeWithCompletion:(CIPasscodeEnteredCompletionBlock _Nonnull)completion;
- (void) showPeripheralSettings;
- (void) showGeneralAlert:(NSString* _Nullable)message withTitle:(NSString* _Nonnull)title;

/**
 A background isolation queue which is used for isolation of high-level operations throughout the project.
 You may want to use CIAsyncronousOperation instances in conjunction with this queue - see CIAsyncronousOperation.swift for more details
 */
- (void) activateSingleAppMode:(BOOL)activate completion:(void(^ _Nullable)())completion;
@property(nonatomic, strong, readonly, nonnull) NSOperationQueue* isolationQueue;

/**
 A single lazily-created persistence background processing queue for the entire application. Use it to synchronize any background procesing related to persistence service that is needed to be performed troughout the app. This allows to constrain access to the persistent storage resource for multiple consumers.
 You may want to use CIPersistenceOperation instances in conjunction with this queue - see CIPersistenceOperation.swift for more details
 */
@property(nonatomic, strong, readonly, nonnull) NSOperationQueue* persistenceBackgroundProcessingQueue;

@end
