//
//  CIVitalSignViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIVitalSignViewController.h"
#import "CIVitalSignHistoryViewController.h"
#import "CIVitalSignInputViewController.h"
#import "CISettings.h"
#import "UOMHelper.h"
#import "CIAppliance-Swift.h"


#define INPUT_BUTTON_X              377
#define INPUT_BUTTON_WIDTH          600

#define INPUT_BUTTON_Y1             159
#define INPUT_BUTTON_Y2             356
#define INPUT_BUTTON_Y3             553
#define INPUT_BUTTON_Y4             465
#define INPUT_BUTTON_HEIGHT_2       270
#define INPUT_BUTTON_HEIGHT_3       182

#define INPUT_BUTTON_FONT_SIZE      40

#define INPUT_BUTTON_TEXT_REVIEW    @"Review History"


@interface CIVitalSignViewController ()<CIVitalSignInputViewControllerDelegate, PFMResultsDelegate,CIBluetoothReadingViewControllerDelegate>

@property(nonatomic, assign) CIVitalOptionsType vitalOptions;

@property(nonatomic, readonly) CIApplianceManager* manager;

@property(weak, nonatomic) IBOutlet CIButton *buttonBrowseLibrary;

@end


@implementation CIVitalSignViewController
{
    CIButton* _wirelessEntryButton;
    CIButton* _manualEntryButton;
    CIButton* _reviewButton;
}

#pragma mark - Initialization

- (id) initWithCoder:(NSCoder *)aDecoder
{
    if(self = [super initWithCoder:aDecoder])
    {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onDataUpdated:) name:NOTIFICATION_DATA_UPDATED object:self.manager];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onAppDataReceived:) name:NOTIFICATION_APP_DATA_RECEIVED object:nil];
    }
    
    return self;
}

#pragma mark - Externals

- (void) setMeasurementType:(CIMeasurementType)measurementType
{
    _measurementType = measurementType;
    
    /*
     Retrieve available vital options (possible ways of retrieving measurements), based on the new measurement type
     */
    self.vitalOptions = [CISettings getVitalOptions:measurementType];
}

#pragma mark - State Restoration

- (void) encodeRestorableStateWithCoder:(NSCoder*)coder
{
	[super encodeRestorableStateWithCoder:coder];
	[coder encodeInt:self.measurementType forKey:@"measurementType"];
}

- (void) decodeRestorableStateWithCoder:(NSCoder*)coder
{
	[super decodeRestorableStateWithCoder:coder];
	self.measurementType = [coder decodeIntForKey:@"measurementType"];
}

#pragma mark - UI

- (void) viewDidLoad
{
	[super viewDidLoad];
	
	/*
	 Retrieve vitals
	 */
//	[self.manager.vitalsInteractor updatePatientVitals:
//	 
//	 ^(BOOL success, NSArray * _Nullable errors)
//	{
//		dispatch_async(dispatch_get_main_queue(),
//					   ^
//		{
//			[self configElements];
//		});
//	}];
}

- (void) viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];

    [self configElements];
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            [self logNavigationEvent:@"View_Weight"];
            break;
        case CIMeasurementTypeBloodPressure:
            [self logNavigationEvent:@"View_Blood_Pressure"];
            break;
        case CIMeasurementTypeBloodSugar:
            [self logNavigationEvent:@"View_Blood_Sugar"];
            break;
        case CIMeasurementTypeOxygen:
            [self logNavigationEvent:@"View_Oxygen"];
            break;
        case CIMeasurementTypeTemperature:
            [self logNavigationEvent:@"View_Teperature"];
            break;
        case CIMeasurementTypePeakFlow:
            [self logNavigationEvent:@"View_Peak_Flow"];
            break;
        case CIMeasurementTypePedometer:
            [self logNavigationEvent:@"View_Pedometer"];
            break;
        default:
            break;
    }
    
    if ([CIAppDelegate sharedDelegate].isUsingSingleAppMode) {
        dispatch_async(dispatch_get_main_queue(), // Queue this on the main thread
                       ^{
                           if (!UIAccessibilityIsGuidedAccessEnabled()) {
                               UIAccessibilityRequestGuidedAccessSession(YES, ^(BOOL didSucceed) {
                                   if (didSucceed ) {
                                       //(@"entered guided access");
                                   } else {
                                       //(@"failed to enter guided access");
                                   }
                               });
                           }
                       });
    }
}

- (void) viewWillDisappear:(BOOL)animated
{
    if([self.navigationController.viewControllers indexOfObject:self] == NSNotFound){
        [super viewWillDisappear:animated];
        
        _wirelessEntryButton = nil;
        _manualEntryButton = nil;
        _reviewButton = nil;
    }
}

- (void) onAppDataReceived:(NSNotification*)notification
{
    NSDictionary* dict = notification.userInfo;
    BOOL healthSessionMeasurement = NO;
    [self.manager handleAppDataReceived:dict treatAsHealthSessionMeasurement:&healthSessionMeasurement measurement:NULL];
}

- (void) onDataUpdated:(NSNotification*)notification
{
    [self configElements];
}

- (void) configElements
{
    self.headerView.title = [self title];
    
    [_buttonBrowseLibrary setTitle:[CISettings libraryButtonTitle] forState:UIControlStateNormal];

    [self configReadingElements];
    
    [self configReadingButtons];

    self.staticTextLabel.text = [self staticText];
}

- (void) configReadingElements
{
    
    CIApplianceManager* manager = self.manager;
    
    CIMeasurement* measurement = [manager getMostRecentMeasurementByType:self.measurementType];
    
	NSSet* values = measurement.values;
    
    NSString* unit = nil;
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        {
            //unit = UOM_DISPLAY_LBS;
            int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_WEIGHT];
            
            if (segIndex == 0) {
                unit = UOM_DISPLAY_LBS;
            } else {
                unit = UOM_DISPLAY_KILO;
            }

        }
            break;
        case CIMeasurementTypeBloodPressure:
        {
            unit = UOM_DISPLAY_MMHG;
        }
            break;
        case CIMeasurementTypeBloodSugar:
        {
            //unit = UOM_DISPLAY_MGDL;
            int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_GLUCOSE];
            
            if (segIndex == 0) {
                unit = UOM_DISPLAY_MGDL;
            } else {
                unit = UOM_DISPLAY_MMOLL;
            }
        }
            break;
        case CIMeasurementTypeOxygen:
        {
            unit = UOM_DISPLAY_PCT;
        }
            break;
        case CIMeasurementTypeTemperature:
        {
            //unit = UOM_DISPLAY_DEGF;
            int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_TEMP];
            
            if (segIndex == 0) {
                unit = UOM_DISPLAY_DEGF;
            } else {
                unit = UOM_DISPLAY_DEGC;
            }
        }
            break;
        case CIMeasurementTypePeakFlow:
        {
            unit = UOM_DISPLAY_LMIN;
        }
            break;
        case CIMeasurementTypePedometer:
        {
            unit = NSLocalizedString(@"steps/day", nil);
        }
            break;
            
        default:
            break;
    }

    NSString* reading = nil;
    if(measurement){
        
        CIMeasurementValue *value = [values anyObject];
        NSLog(@"%d",value.value.intValue);
        if (value.value.intValue < -1)
        {
            reading = @"NR";
        }
        else
        {
        switch (_measurementType) {
            case CIMeasurementTypeWeight:
            {
                int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_WEIGHT];
                CIMeasurementValue* value = [values anyObject];
                
                // WCJ UOM
                double weight = [UOMHelper convertWeightValueToUOM:value.value unitIndex:segIndex];
                if (segIndex == UOM_DEFAULT_UOM) {
                    reading = [NSString stringWithFormat:@"%.1f", weight];
                } else {
                    reading = [NSString stringWithFormat:@"%.2f", weight];
                }
            }
                break;
            case CIMeasurementTypeBloodPressure:
            {
                CIMeasurementValue* value1 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeSystolic]]] anyObject];
                CIMeasurementValue* value2 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeDiastolic]]] anyObject];
                
                reading = [NSString stringWithFormat:@"%ld/%ld", (long)[value1.value integerValue], (long)[value2.value integerValue]];
            }
                break;
            case CIMeasurementTypeBloodSugar:
            {
                int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_GLUCOSE];
                CIMeasurementValue* value = [values anyObject];
                
                // WCJ UOM
                double glucose = [UOMHelper convertGlucoseValueToUOM:value.value unitIndex:segIndex];
                //reading = [NSString stringWithFormat:@"%.1f", glucose];
                if (segIndex == UOM_DEFAULT_UOM) {
                    reading = [NSString stringWithFormat:@"%.0f", glucose];
                } else {
                    reading = [NSString stringWithFormat:@"%.1f", glucose];
                }
            }
                break;
            case CIMeasurementTypeOxygen:
            {
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeOxygen]]] anyObject];
                reading = [NSString stringWithFormat:@"%.1f", [value.value doubleValue]];
            }
                break;
            case CIMeasurementTypeTemperature:
            {
                int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_TEMP];
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeTemperature]]] anyObject];

                // WCJ UOM
                double temperature = [UOMHelper convertTemperatureValueToUOM:value.value unitIndex:segIndex];
                reading = [NSString stringWithFormat:@"%.1f", temperature];
            }
                break;
            case CIMeasurementTypePeakFlow:
            {
                CIMeasurementValue* value1 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypePeakExp]]] anyObject];
                
                if (value1.value.intValue <= 0) {
                    reading = @"NR";
                } else {
                    reading = [NSString stringWithFormat:@"%.0f", [value1.value doubleValue]];
                }
            }
                break;
            case CIMeasurementTypePedometer:
            {
                CIMeasurementValue* value1 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeWalkingSteps]]] anyObject];
            
                reading = [NSString stringWithFormat:@"%i", [value1.value intValue]];
            }
                break;
                
            default:
                break;
        }
        }
    }
    else{
        reading = NSLocalizedString(@"N/A", nil);
    }
    
    self.readingUnitLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Last Reading (%@)", nil), unit];
    self.readingValueLabel.text = reading;
    
    if(measurement){
        NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
        [formatter setDateFormat:@"h:mma"];
        self.readingTimeLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Last Read at %@", nil),[formatter stringFromDate:measurement.dateCaptured]];
    }
    else{
        self.readingTimeLabel.text = NSLocalizedString(@"No Reading", nil);
    }
}

- (void) configReadingButtons
{
    // There is a screen during the activation process that will let the provider customize what vitals are supported as manual and which ones include wireless. Global configuration settings in the app will dictate what buttons to show.
    
    if (self.vitalOptions != CIVitalOptionsBoth) {
        // Show 2 buttons - manual or wireless input and review.
        if (self.vitalOptions == CIVitalOptionsManual) {
            // Manual input
            _manualEntryButton = [CIButton makeButton:CGRectMake(INPUT_BUTTON_X, INPUT_BUTTON_Y1, INPUT_BUTTON_WIDTH, INPUT_BUTTON_HEIGHT_2) title:NSLocalizedString(@"Enter Manually", nil) fontSize:INPUT_BUTTON_FONT_SIZE target:self action:@selector(onManualEntryButtonClicked:)];
            [self.view addSubview:_manualEntryButton];
        }
        else if (self.vitalOptions == CIVitalOptionsWireless) {
            // Wireless input
            _wirelessEntryButton = [CIButton makeButton:CGRectMake(INPUT_BUTTON_X, INPUT_BUTTON_Y1, INPUT_BUTTON_WIDTH, INPUT_BUTTON_HEIGHT_2) title:NSLocalizedString(@"Use Device", nil) fontSize:INPUT_BUTTON_FONT_SIZE target:self action:@selector(onWirelessEntryButtonClicked:)];
            [self.view addSubview:_wirelessEntryButton];
        }
        
        // Review
        _reviewButton = [CIButton makeButton:CGRectMake(INPUT_BUTTON_X, INPUT_BUTTON_Y4, INPUT_BUTTON_WIDTH, INPUT_BUTTON_HEIGHT_2) title:NSLocalizedString(@"Review History", nil) fontSize:INPUT_BUTTON_FONT_SIZE target:self action:@selector(onReviewButtonClicked:)];
        [self.view addSubview:_reviewButton];
    }
    else {
        // Show all three buttons - wireless input, manual input, review.
        _wirelessEntryButton.hidden = NO;
        
        // Wireless input
        _wirelessEntryButton = [CIButton makeButton:CGRectMake(INPUT_BUTTON_X, INPUT_BUTTON_Y1, INPUT_BUTTON_WIDTH, INPUT_BUTTON_HEIGHT_3) title:NSLocalizedString(@"Use Device", nil) fontSize:INPUT_BUTTON_FONT_SIZE target:self action:@selector(onWirelessEntryButtonClicked:)];
        [self.view addSubview:_wirelessEntryButton];
        
        // Manual input
        _manualEntryButton = [CIButton makeButton:CGRectMake(INPUT_BUTTON_X, INPUT_BUTTON_Y2, INPUT_BUTTON_WIDTH, INPUT_BUTTON_HEIGHT_3) title:NSLocalizedString(@"Enter Manually", nil) fontSize:INPUT_BUTTON_FONT_SIZE target:self action:@selector(onManualEntryButtonClicked:)];
        [self.view addSubview:_manualEntryButton];
        
        // Review
        _reviewButton = [CIButton makeButton:CGRectMake(INPUT_BUTTON_X, INPUT_BUTTON_Y3, INPUT_BUTTON_WIDTH, INPUT_BUTTON_HEIGHT_3) title:NSLocalizedString(@"Review History", nil) fontSize:INPUT_BUTTON_FONT_SIZE target:self action:@selector(onReviewButtonClicked:)];
        [self.view addSubview:_reviewButton];
    }
}

- (NSString*) title
{
    NSString* t = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            t = NSLocalizedString(@"Weight", nil);
            break;
        case CIMeasurementTypeBloodPressure:
            t = NSLocalizedString(@"Blood Pressure", nil);
            break;
        case CIMeasurementTypeBloodSugar:
            t =NSLocalizedString(@"Blood Sugar", nil);
            break;
        case CIMeasurementTypeOxygen:
            t = NSLocalizedString(@"Oxygen %", nil);
            break;
        case CIMeasurementTypeTemperature:
            t = NSLocalizedString(@"Temperature", nil);
            break;
        case CIMeasurementTypePeakFlow:
            t = NSLocalizedString(@"Spirometer", nil);
            break;
        case CIMeasurementTypePedometer:
            t = NSLocalizedString(@"Pedometer", nil);
            break;
            
        default:
            break;
    }
    
    return t;
}

- (NSString*) staticText
{
    NSString* t = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            t =  NSLocalizedString(@"Weight can be related to the overall health of the body. Each person has an optimal target weight range, and tracking possible weight changes is used as part of overall health monitoring.", nil);
            break;
        case CIMeasurementTypeBloodPressure:
            t = NSLocalizedString(@"Blood pressure is measured in two numbers - the systolic first, followed by the diastolic. It may be read as 120 over 80 or written as 120/80.  Readings are usually taken from the left arm.", nil);
            break;
        case CIMeasurementTypeBloodSugar:
            t = NSLocalizedString(@"The blood sugar concentration or blood glucose level is the amount of glucose (sugar) in the blood. Its measurement is important for health management, especially for people with diabetes.", nil);
            break;
        case CIMeasurementTypeOxygen:
            t =NSLocalizedString( @"Pulse oximetry, or reflectance pulse oximetry, measures the body’s oxygen (O2) saturation (level). Measuring your oxygenation status helps your care team to monitor your overall health.", nil);
            break;
        case CIMeasurementTypeTemperature:
            t = NSLocalizedString(@"Temperature is an indication of the body's ability to both shed and generate heat, rated in degrees of Fahrenheit or Celsius. Body temperatures can be taken in several locations, including: the mouth, the forehead, and the armpits.", nil);
            break;
        case CIMeasurementTypePeakFlow:
            t =NSLocalizedString( @"Spirometer measures the amount of air inhaled and exhaled from the lungs. The numbers obtained are Peak Expiratory Flow (PEF), displayed in L/min; and Forced Vital Capacity (FVC) and Forced Expiratory Volume (FEV1), both displayed in liters. An FEV1/FVC ratio is calculated from these readings.", nil);
            break;
        case CIMeasurementTypePedometer:
            t = NSLocalizedString(@"Your pedometer records the number of steps you have taken in a 24 hour period.  The time starts at midnight every night, so this number is the number of steps you took yesterday.  A goal for a healthy person is to take 10,000 steps everyday.", nil);
            break;
            
        default:
            break;
    }
    
    return t;
}

- (IBAction) onWirelessEntryButtonClicked:(id)sender
{
    DLog(@"Use Wireless Device");
    NSUserDefaults *userdefaults = [NSUserDefaults standardUserDefaults];

    switch (self.measurementType) {
        case CIMeasurementTypePeakFlow: //Peak Flow is not an iHealth device
        {
            UIStoryboard * peakFlowStoryboard = [UIStoryboard storyboardWithName:@"PeakFlowMeterStoryboard" bundle:nil];
            
            PFMRootViewController* initialViewController = (PFMRootViewController*)[peakFlowStoryboard instantiateInitialViewController];
			initialViewController.resultsDelegate = self;
            
            [self showViewController:initialViewController sender:self];
            break;
            
        }

// ----------------------------------------------------------------------------
        case CIMeasurementTypeOxygen: // WCJ TEMPORARY - added case for Pulse Ox to route to Nonin.  This temporarily routes all pulse ox wireless calls away from iHealth (default)
        {
            NSString *vendor = [userdefaults valueForKey:@"Pulse Oximeter"];
            
            if ([vendor isEqualToString:@"Nonin"]) {
                UIStoryboard * pulseOxStoryboard = [UIStoryboard storyboardWithName:@"NoninPulseOxStoryboard" bundle:nil];
                
                UIViewController* initialNPOViewController = (UIViewController*)[pulseOxStoryboard instantiateInitialViewController];
                //initialNPOViewController.resultsDelegate = self;
                
                [self showViewController:initialNPOViewController sender:self];
                
            }
            else{
                [[CIAppDelegate sharedDelegate] tryLaunchMeasurementAppWithType:self.measurementType];
            }
            
            break;
        }

            
        case CIMeasurementTypeWeight:
        {
//            UIStoryboard * andWeightStoryboard = [UIStoryboard storyboardWithName:@"andWeightScaleStoryboard" bundle:nil];
//            
//            AnDWeightScaleViewController* initialANDWSViewController = (AnDWeightScaleViewController*)[andWeightStoryboard instantiateInitialViewController];
//            //initialNPOViewController.resultsDelegate = self;
//
//            initialANDWSViewController.isfromHealthSession = @0;
//            initialANDWSViewController.delegate = self;
//            initialANDWSViewController.callingController = self;
//
//            [self showViewController:initialANDWSViewController sender:self];

            NSString *vendor = [userdefaults valueForKey:@"Weight Scale"];
            if ([vendor isEqualToString:@"AnD"]){
                UIStoryboard * andWeightStoryboard = [UIStoryboard storyboardWithName:@"andWeightScaleStoryboard" bundle:nil];
                
                AnDWeightScaleViewController* initialANDWSViewController = (AnDWeightScaleViewController*)[andWeightStoryboard instantiateInitialViewController];
                //initialNPOViewController.resultsDelegate = self;
                initialANDWSViewController.isfromHealthSession = @0;
                initialANDWSViewController.delegate = self;
                initialANDWSViewController.callingController = self;
                [self showViewController:initialANDWSViewController sender:self];
                break;

            }
            else{
                [[CIAppDelegate sharedDelegate] tryLaunchMeasurementAppWithType:self.measurementType];
            }

            break;
        }
            
        case CIMeasurementTypeBloodPressure: // WCJ TEMPORARY
        {
            //UIStoryboard *AnDBPstoryboard = [UIStoryboard storyboardWithName:@"CIBluetoothReading" bundle:nil];
            NSString *vendor = [userdefaults valueForKey:@"BP Cuff"];
            
            if ([vendor isEqualToString:@"AnD"]) {
                UIStoryboard *AnDBPstoryboard = [UIStoryboard storyboardWithName:@"CIBluetoothReading" bundle:nil];

                CIBluetoothReadingViewController * initialStoryBoard = (CIBluetoothReadingViewController *)[AnDBPstoryboard instantiateInitialViewController];
            
                initialStoryBoard.isfromHealthSession = @0;
                initialStoryBoard.delegate = self;
                initialStoryBoard.callingController = self;
            
                [self showViewController:initialStoryBoard sender:self];
                break;
        
            }
            else {
                [[CIAppDelegate sharedDelegate] tryLaunchMeasurementAppWithType:self.measurementType];
            }
        }

// ----------------------------------------------------------------------------
            
        default:
        {
            [[CIAppDelegate sharedDelegate] tryLaunchMeasurementAppWithType:self.measurementType];
        }
            break;
    }
}

- (void) peakFlowViewController:(PFMRootViewController*)peakFlowViewController didCaptureResultWithPef:(NSInteger)pef fev:(float)fev fvc:(float)fvc ratio:(float)ratio onDate:(NSDate*)date
{
	[peakFlowViewController dismissViewControllerAnimated:YES completion:NULL];
	
	/*
	 Peak Flow measurement has been successfully captured. Persist it and upload
	 */
	[self.manager saveMeasurement:CIMeasurementTypePeakFlow
					 dateCaptured:date
						   value1:pef
						   value2:fev
						   value3:fvc
						   value4:ratio
				peakFlowAutomated:YES
			   pendingAdHocUpload:YES];
	
	[self.manager uploadAdHocMeasurements];
}

- (void) peakFlowViewControllerDidCancel:(PFMRootViewController*)peakFlowViewController
{
	[peakFlowViewController dismissViewControllerAnimated:YES completion:NULL];
}


#pragma AnDBPcuffmeasurmentdelegate
-(void)BluetoothDevicedidcapturemeasurment:(CIMeasurement *)measurement
{
    [self.navigationController pushViewController:self animated:YES];
}


- (IBAction)onManualEntryButtonClicked:(id)sender
{
    DLog(@"Manual Data Entry");
	[self performSegueWithIdentifier:@"ShowManualInput" sender:self];
}

- (IBAction)onReviewButtonClicked:(id)sender
{
    DLog(@"Review History");
    [self performSegueWithIdentifier:@"ShowReviewHistory" sender:self];
}

#pragma mark CIVitalSignInputViewControllerDelegate

- (void) vitalSignInputController:(CIVitalSignInputViewController *)controller didCompleteWithMeasurement:(CIManualMeasurement*)measurementData
{
    [self.navigationController popViewControllerAnimated:YES];
    
    /*
     User entered a measurement. Now persist it and upload as an AdHoc measurement
     */
    [self.manager saveMeasurement:measurementData.type
                     dateCaptured:measurementData.dateCaptured
                           value1:measurementData.value1
                           value2:measurementData.value2
                           value3:measurementData.value3
                           value4:measurementData.value4
                peakFlowAutomated:NO
               pendingAdHocUpload:YES];
    
    [self.manager uploadAdHocMeasurements];
}

- (void) vitalSignInputControllerDidCancel:(CIVitalSignInputViewController*)controller
{
	[self.navigationController popViewControllerAnimated:YES];
    NSLog(@"Hello");
}

#pragma mark - Navigation

- (BOOL) shouldPerformSegueWithIdentifier:(NSString *)identifier sender:(id)sender
{
    if ([identifier isEqualToString:@"VitalsBrowseLibrary"]) {
        if (![CIAppDelegate sharedDelegate].isConnectionAvailable) {
            UIAlertView* alert = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"No Network Connection", nil) message:NSLocalizedString(@"Please check your internet connection and try again.\nIf you receive this message again, please contact support.", nil) delegate:nil cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
            [alert show];
            return NO;
        }
    }
    
    return YES;
}

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
	NSString* identifier = segue.identifier;
	
    if([identifier isEqualToString:@"ShowReviewHistory"])
	{
        CIVitalSignHistoryViewController* des = (CIVitalSignHistoryViewController*)[segue destinationViewController];
        des.measurementType = self.measurementType;
    }
    else if([identifier isEqualToString:@"ShowManualInput"])
	{
        CIVitalSignInputViewController* des = (CIVitalSignInputViewController*)[segue destinationViewController];
        des.measurementType = self.measurementType;
        des.delegate = self;
    }
}


#pragma mark create alt UOM values

- (int)getSegmentForKey:(NSString *)keyName
{
    int segIndex = 0;
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSNumber *segment = [defaults objectForKey:keyName];
    if (segment != nil) {
        segIndex = [segment integerValue];
    }
    return segIndex;
}

//+ (double)convertWeightValueToUOM:(NSNumber*)valueInLb unitIndex:(int)segment;
- (double) convertWeightIfNecessary:(double)weightInLb;
{
    double newWeight = weightInLb;
    
    int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_WEIGHT];
    
    if (segIndex == 1) {
        newWeight = weightInLb / 2.20462;        // convert lb to kg
        //newWeight = weightInLb / 2.204;        // convert lb to kg
    }
    
    return newWeight;
}


- (double) convertGlucoseIfNecessary:(double)glucoseInMGDL;
{
    double newGlucose = glucoseInMGDL;
    
    int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_GLUCOSE];
    
    if (segIndex == 1) {
        newGlucose = glucoseInMGDL / 18;        // convert mg/dL to mmol/L
    }
    
    return newGlucose;
}

- (double) convertTemperatureIfNecessary:(double)tempInF;
{
    double newTemp = tempInF;
    double tempTemp;
    
    int segIndex = [self getSegmentForKey: UOM_USERDEFAULT_KEY_TEMP];
    
    if (segIndex == 1) {
        tempTemp = tempInF - 32;        // convert F to C
        newTemp = tempTemp * 9 / 5;
    }
    
    return newTemp;
}


@dynamic manager;

- (CIApplianceManager*) manager
{
	return 	[[CIAppDelegate sharedDelegate] applianceManager];
}

- (void) dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
