//
//  CIVitalSignInputViewController.m
//  CIAppliance
//
//  Created by Oren Leavitt on 3/9/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import "CIVitalSignInputViewController.h"
#import "CITextField.h"
#import "UOMHelper.h"
#import "CIAppliance-Swift.h"


#define INPUT_GROUP1_X2         277
#define INPUT_GROUP2_X2         527

#define INPUT_GROUP1_X3         146
#define INPUT_GROUP2_X3         402
#define INPUT_GROUP3_X3         658

#define INPUT_GROUP1_X4         60
#define INPUT_GROUP2_X4         288
#define INPUT_GROUP3_X4         516

#define INPUT_NAME_X            -112
#define INPUT_UOM_X             112


@interface CIVitalSignInputViewController()<UITextFieldDelegate, CITextFieldDelegate, TimePopoverDelegate,CIVitalSignInputViewControllerDelegate>

@property(nonatomic, strong) TimePopover* timePopover;
@property(nonatomic, strong) NSDate* customTime;

@property(nonatomic, weak) IBOutlet UIButton* customTimeButton;
@property(nonatomic, weak) UISegmentedControl* unitSelection;

@end


@implementation CIVitalSignInputViewController
{
    NSNumber* _value1;
    NSNumber* _value2;
    NSNumber* _value3;
    NSNumber* _value4;
    NSCharacterSet* _integerCharSet;
    NSCharacterSet* _decimalCharSet;
    NSNumberFormatter* _formatter;
    BOOL _isValid1;
    BOOL _isValid2;
    BOOL _isValid3;
    BOOL _isValid4;
    
    // WCJ
    int _minValueAllowed;
    int _maxValueAllowed;
    int _decimalPlacesAllowed;
}

#pragma mark - State Restoration

- (void) encodeRestorableStateWithCoder:(NSCoder*)coder
{
	[super encodeRestorableStateWithCoder:coder];

	[coder encodeInt:self.measurementType forKey:@"measurementType"];
	
	/*
	 The delegate might be a view controller (which must support the UIStateRestoring)
	 */
//	if([self.delegate conformsToProtocol:@protocol(UIStateRestoring)])
	if([self.delegate respondsToSelector:@selector(encodeRestorableStateWithCoder:)] ||
	   [self.delegate respondsToSelector:@selector(decodeRestorableStateWithCoder:)])
	{
		[coder encodeObject:self.delegate forKey:@"delegate"];
	}
}

- (void) decodeRestorableStateWithCoder:(NSCoder*)coder
{
	[super decodeRestorableStateWithCoder:coder];
	
	self.measurementType = [coder decodeIntForKey:@"measurementType"];

	/*
	 The delegate might be just a view controller (which must support the UIStateRestoring)
	 */
	self.delegate = [coder decodeObjectForKey:@"delegate"];
	
	/*
	 Otherwise it's the shared CIHealthSessionPresenter; TODO: redo this
	 */
	if(!self.delegate)
		self.delegate = [CIHealthSessionPresenter sharedPresenter];
}

#pragma mark - UI

- (void) viewDidLoad
{
    [super viewDidLoad];
   // DLog("load");
    
    _integerCharSet = [NSCharacterSet characterSetWithCharactersInString:@"0123456789"];
    _decimalCharSet = [NSCharacterSet characterSetWithCharactersInString:@".0123456789"];

    _formatter = [[NSNumberFormatter alloc] init];
    [_formatter setNumberStyle: NSNumberFormatterDecimalStyle];
    [_formatter setMaximumIntegerDigits:3];

    _labelMeasurment1.textColor = [UIColor darkGrayColor];
    _labelUom1.textColor = [UIColor colorWithWhite:0.5 alpha:1.0];
    _labelMeasurment2.textColor = [UIColor darkGrayColor];
    _labelUom2.textColor = [UIColor colorWithWhite:0.5 alpha:1.0];
    _labelMeasurment3.textColor = [UIColor darkGrayColor];
    _labelUom3.textColor = [UIColor colorWithWhite:0.5 alpha:1.0];
    _labelMeasurment4.textColor = [UIColor darkGrayColor];
    _labelUom4.textColor = [UIColor colorWithWhite:0.5 alpha:1.0];
    
    [self configureTextField:_textField1];
    [self configureTextField:_textField2];
    [self configureTextField:_textField3];
    [self configureTextField:_textField4];
    
    self.headerView.showHomeIcon = NO;
    
   
}

#pragma mark - UISegmentedControl / UOM methods

//#define UOM_DISPLAY_KILO                @"Kg"
//#define UOM_DISPLAY_DEGC                @"°C"
//#define UOM_DISPLAY_MMOLL               @"mmol/L"

- (void) weightUnitControlTapped:(UISegmentedControl *)control;
{
    int x = control.selectedSegmentIndex;
    [self configureWeightUOM:x];
    
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSNumber *segment = [NSNumber numberWithInt:x];
    [defaults setObject:segment forKey:UOM_USERDEFAULT_KEY_WEIGHT];
    [defaults synchronize];
}

- (void) glucoseUnitControlTapped:(UISegmentedControl *)control;
{
    int x = control.selectedSegmentIndex;
    [self configureGlucoseUOM:x];
    
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSNumber *segment = [NSNumber numberWithInt:x];
    [defaults setObject:segment forKey:UOM_USERDEFAULT_KEY_GLUCOSE];
    [defaults synchronize];
}

- (void) temperatureUnitControlTapped:(UISegmentedControl *)control;
{
    int x = control.selectedSegmentIndex;
    [self configureTemperatureUOM:x];
    
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSNumber *segment = [NSNumber numberWithInt:x];
    [defaults setObject:segment forKey:UOM_USERDEFAULT_KEY_TEMP];
    [defaults synchronize];
}

//- (int)getDefaultSegmentForKey:(NSString *)keyName
//{
//    int segIndex = 0;
//    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
//    NSNumber *segment = [defaults objectForKey:keyName];
//    if (segment != nil) {
//        segIndex = [segment integerValue];
//    }
//    return segIndex;
//}
//
- (int) setupUOMControl:(NSString*)unit1 unit2:(NSString*)unit2 action:(SEL)act userDefaultKey:(NSString *)keyName;
{
    NSArray *buttonItems = [NSArray arrayWithObjects:unit1, unit2, nil];
    BOOL useTint = [self respondsToSelector:@selector(tintColor)]; // iOS 7 and up
    
    int seg = [UOMHelper getDefaultUOMIndexForKey:keyName];
    
    UISegmentedControl *showControl = [[UISegmentedControl alloc] initWithItems:buttonItems];
    showControl.frame = CGRectMake(32, 32, 150, 40);
    showControl.tintColor = (useTint ? [UIColor blackColor] : [UIColor colorWithWhite:0.6f alpha:1.0f]);
    showControl.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    showControl.selectedSegmentIndex = seg;
    //showControl.backgroundColor = [UIColor grayColor];
    showControl.exclusiveTouch = YES;
    
    [showControl addTarget:self action:act forControlEvents:UIControlEventValueChanged];
    [self.headerView addSubview:showControl];
    self.unitSelection = showControl;
    
    return seg;
}

- (void) configureWeightUOM:(int)selectedSegment;
{
    switch (selectedSegment) {
        case 1:
            self.labelMeasurment2.text = NSLocalizedString(@"Kilograms", nil);
            self.labelUom2.text = [NSString stringWithFormat:@" (%@)", UOM_DISPLAY_KILO];
            _minValueAllowed = 0;
            _maxValueAllowed = 600;
            _decimalPlacesAllowed = MAX_DECIMAL_PLACES_KGS;
            break;
            
        default: // UOM_DEFAULT_UOM = 0
            self.labelMeasurment2.text = NSLocalizedString(@"Pounds", nil);
            self.labelUom2.text = [NSString stringWithFormat:@" (%@)", UOM_DISPLAY_LBS];
            _minValueAllowed = 0;
            _maxValueAllowed = 600;
            _decimalPlacesAllowed = MAX_DECIMAL_PLACES_LBS;
            break;
    }
}

- (void) configureGlucoseUOM:(int)selectedSegment;
{
    switch (selectedSegment) {
        case 1:
            self.labelUom2.text = [NSString stringWithFormat:@" (%@)", UOM_DISPLAY_MMOLL];
            _minValueAllowed = 1;
            _maxValueAllowed = 34;
            _decimalPlacesAllowed = MAX_DECIMAL_PLACES_MMOL;
            break;
            
        default: // UOM_DEFAULT_UOM = 0
            self.labelUom2.text = [NSString stringWithFormat:@" (%@)", UOM_DISPLAY_MGDL];
            _minValueAllowed = 20;
            _maxValueAllowed = 600;
            _decimalPlacesAllowed = MAX_DECIMAL_PLACES_MGDL;
            break;
    }
}

- (void) configureTemperatureUOM:(int)selectedSegment;
{
    switch (selectedSegment) {
        case 1:
            self.labelUom2.text = [NSString stringWithFormat:@" (%@)", UOM_DISPLAY_DEGC];
            _minValueAllowed = 30;
            _maxValueAllowed = 50;
            _decimalPlacesAllowed = MAX_DECIMAL_PLACES_DEGC;
            break;
            
        default: // UOM_DEFAULT_UOM = 0
            self.labelUom2.text = [NSString stringWithFormat:@" (%@)", UOM_DISPLAY_DEGF];
            _minValueAllowed = 90;
            _maxValueAllowed = 110;
            _decimalPlacesAllowed = MAX_DECIMAL_PLACES_DEGF;
            break;
    }
}

//// if selected unit is not = 0 (lbs) then convert
//- (double)getNormalizedWeightMeasurement;
//{
//    double weightValue = [_value2 doubleValue];
//    if (self.unitSelection.selectedSegmentIndex != UOM_DEFAULT_UOM) {
//        double convertedWeightValue = weightValue * 2.20462;        // convert Kg to Lb
//        weightValue = convertedWeightValue;
//    }
//    return weightValue;
//}
//
//// if selected unit is not = 0 (mg/dL) then convert
//- (double)getNormalizedGlucoseMeasurement;
//{
//    double glucoseValue = [_value2 doubleValue];
//    if (self.unitSelection.selectedSegmentIndex != UOM_DEFAULT_UOM) {
//        double convertedGlucoseValue = glucoseValue * 18;        // convert mmol/L to mg/dL
//        glucoseValue = convertedGlucoseValue;
//    }
//    return glucoseValue;
//}
//
//// if selected unit is not = 0 (F) then convert
//- (double)getNormalizedTemperatureMeasurement;
//{
//    double temperatureValue = [_value2 doubleValue];
//    if (self.unitSelection.selectedSegmentIndex != UOM_DEFAULT_UOM) {
//        double convertedTempValue1 = temperatureValue * 9;        // convert C to F
//        double convertedTempValue2 = convertedTempValue1 / 5;
//        double convertedTempValue3 = convertedTempValue2 + 32;
//        temperatureValue = convertedTempValue3;
//    }
//    return temperatureValue;
//}



#pragma mark - utils

- (void) configureTextField:(UITextField*)textField
{
    // TODO: Roll our own iPhone style decimal keypad since iPad does not support it.
    textField.layer.borderWidth = 2.0;
    textField.keyboardType = UIKeyboardTypeDecimalPad;
    textField.delegate = self;
    textField.inputAssistantItem.trailingBarButtonGroups = @[];
    textField.inputAssistantItem.leadingBarButtonGroups = @[];
}

- (void) viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    _nextButton.enabled = NO;
    
    switch (_measurementType) {
            
        case CIMeasurementTypeWeight:
        {
            [self logNavigationEvent:@"Manual_Input_Weight"];
            self.headerView.title = NSLocalizedString(@"Weight", nil);
            [self showOneInput:NSLocalizedString(@"Pounds", nil) uom:UOM_DISPLAY_LBS];
            [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:15];
            [_textField2 becomeFirstResponder];
            _textField2.returnKeyType = UIReturnKeyDone;
            
            // WCJ
            int seg = [self setupUOMControl:UOM_DISPLAY_LBS unit2:UOM_DISPLAY_KILO action:@selector(weightUnitControlTapped:) userDefaultKey:UOM_USERDEFAULT_KEY_WEIGHT];
            [self configureWeightUOM:seg];

            break;
        }
            
        case CIMeasurementTypeBloodPressure:
        {
            [self logNavigationEvent:@"Manual_Input_Blood_Pressure"];
            self.headerView.title = NSLocalizedString(@"Blood Pressure", nil);
            [self showThreeInputs:NSLocalizedString(@"Systolic", nil) uom1:UOM_DISPLAY_MMHG name2:NSLocalizedString(@"Diastolic", nil) uom2:UOM_DISPLAY_MMHG name3:NSLocalizedString(@"Pulse", nil) uom3:UOM_DISPLAY_BPM];
            NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
            if ([preferredLanguage  isEqual:@"fr-US"])
            {
                [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:-5];
                [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:3];
                [self adjustLabels:_labelMeasurment3 labelUom:_labelUom3 withOffset:-4];

                
            }
            else
            {
                [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:-5];
                [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:20];
                [self adjustLabels:_labelMeasurment3 labelUom:_labelUom3 withOffset:8];
                
            }
            [_textField1 becomeFirstResponder];
            _textField1.returnKeyType = UIReturnKeyNext;
            _textField2.returnKeyType = UIReturnKeyNext;
            _textField3.returnKeyType = UIReturnKeyDone;
            break;
        }
        case CIMeasurementTypeBloodSugar:
        {
            [self logNavigationEvent:@"Manual_Input_Blood_Sugar"];
            self.headerView.title = NSLocalizedString(@"Blood Sugar", nil);
            [self showOneInput:NSLocalizedString(@"Glucose", nil) uom:UOM_DISPLAY_MGDL];
            [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:1];
            [_textField2 becomeFirstResponder];
            _textField2.returnKeyType = UIReturnKeyDone;

            // WCJ
            int seg = [self setupUOMControl:UOM_DISPLAY_MGDL unit2:UOM_DISPLAY_MMOLL action:@selector(glucoseUnitControlTapped:) userDefaultKey:UOM_USERDEFAULT_KEY_GLUCOSE];
            [self configureGlucoseUOM:seg];
            
            break;
        }
            
        case CIMeasurementTypeOxygen:
        {
            [self logNavigationEvent:@"Manual_Input_Oxygen"];
            self.headerView.title =NSLocalizedString( @"Oxygen", nil);
            [self showTwoInputs:NSLocalizedString(@"Oxygen", nil) uom1:UOM_DISPLAY_PCT name2:NSLocalizedString(@"Pulse", nil) uom2:NSLocalizedString(@"BPM", nil)];
             NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
            if ([preferredLanguage  isEqual:@"fr-US"])
            {
                [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:22];
                [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:-4];
                
            }
            else
            {
                [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:22];
                [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:33];
                
            }
            [_textField1 becomeFirstResponder];
            _textField1.returnKeyType = UIReturnKeyNext;
            _textField2.returnKeyType = UIReturnKeyDone;
            break;
        
        }
    
        case CIMeasurementTypeTemperature:
        {
            [self logNavigationEvent:@"Manual_Input_Temperature"];
            self.headerView.title = NSLocalizedString(@"Temperature", nil);
            [self showOneInput:NSLocalizedString(@"Temperature", nil) uom:UOM_DISPLAY_DEGF];
            [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:52];
            [_textField2 becomeFirstResponder];
            _textField2.returnKeyType = UIReturnKeyDone;
            
            // WCJ
            int seg = [self setupUOMControl:UOM_DISPLAY_DEGF unit2:UOM_DISPLAY_DEGC action:@selector(temperatureUnitControlTapped:) userDefaultKey:UOM_USERDEFAULT_KEY_TEMP];
            [self configureTemperatureUOM:seg];
            
            break;
        }
            
        case CIMeasurementTypePeakFlow:
            [self logNavigationEvent:@"Manual_Input_Peak_Flow"];
            self.headerView.title = NSLocalizedString(@"Spirometer", nil);
            [self showFourInputs:NSLocalizedString(@"Peak Flow", nil) uom1:UOM_DISPLAY_LMIN name2:NSLocalizedString(@"FEV1", nil) uom2:UOM_DISPLAY_FEV name3:NSLocalizedString(@"FVC", nil) uom3:UOM_DISPLAY_FVC name4:NSLocalizedString(@"FEV1/FVC", nil) uom4:UOM_DISPLAY_FEV1_FCC_Ratio];
            [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:20];
            [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:13];
            [self adjustLabels:_labelMeasurment3 labelUom:_labelUom3 withOffset:13];
            [self adjustLabels:_labelMeasurment4 labelUom:_labelUom4 withOffset:20];
            [_textField1 becomeFirstResponder];
            _textField1.returnKeyType = UIReturnKeyNext;
            _textField2.returnKeyType = UIReturnKeyNext;
            _textField3.returnKeyType = UIReturnKeyNext;
            _textField4.returnKeyType = UIReturnKeyDone;
            break;

        case CIMeasurementTypePedometer:
        {
             NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
            [self logNavigationEvent:@"Manual_Input_Pedometer"];
            self.headerView.title = NSLocalizedString(@"Pedometer", nil);
            [self showTwoInputs:NSLocalizedString(@"Walking", nil) uom1:NSLocalizedString(@"steps/day", nil) name2:NSLocalizedString(@"Running", nil) uom2:NSLocalizedString(@"steps/day", nil)];
            //[self showFourInputs:@"Peak Flow" uom1:UOM_DISPLAY_LMIN name2:@"FEV1" uom2:UOM_DISPLAY_FEV name3:@"FVC" uom3:UOM_DISPLAY_FVC name4:@"FEV1/FVC" uom4:UOM_DISPLAY_FEV1_FCC_Ratio];
            if ([preferredLanguage  isEqual:@"fr-US"])
            {
                [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:-100];
                [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:-1];

            }
            else
            {
                [self adjustLabels:_labelMeasurment1 labelUom:_labelUom1 withOffset:-18];
                [self adjustLabels:_labelMeasurment2 labelUom:_labelUom2 withOffset:-13];

            }
            
            
            [_textField1 becomeFirstResponder];
            _textField1.returnKeyType = UIReturnKeyNext;
            _textField2.returnKeyType = UIReturnKeyDone;
          
            NSDateFormatter* customTimeDateFormatter;
            customTimeDateFormatter = [[NSDateFormatter alloc] init];
            customTimeDateFormatter.dateStyle = NSDateFormatterShortStyle;
            
            if(self.measurementType == CIMeasurementTypePedometer){
                customTimeDateFormatter.timeStyle = NSDateFormatterNoStyle;
                NSString* customTimeText = [customTimeDateFormatter stringFromDate:[self yesterday]];
                [self.customTimeButton setTitle:customTimeText forState:UIControlStateNormal];
                self.customTime = [self yesterday];
                
            }
        }
            break;

        default:
            break;
    }
    
    [self validateAllInput];            // WCJ - why is this called in VWA?
}

#pragma mark Helpers for configuring UI

- (void) showOneInput:(NSString*)name uom:(NSString*)uom
{
    _inputGroup1.hidden = YES;
    _inputGroup2.hidden = NO;
    _inputGroup3.hidden = YES;
    _inputGroup4.hidden = YES;
    
    _labelMeasurment2.text = name;
    _labelUom2.text = [NSString stringWithFormat:@" (%@)", uom];
    _textField2.text = @"";
    
    CGRect frame = _inputGroup2.frame;
    _inputGroup2.frame = CGRectMake(INPUT_GROUP2_X3, frame.origin.y, frame.size.width, frame.size.height);
}

- (void) showTwoInputs:(NSString*)name1 uom1:(NSString*)uom1 name2:(NSString*)name2 uom2:(NSString*)uom2
{
    _inputGroup1.hidden = NO;
    _inputGroup2.hidden = NO;
    _inputGroup3.hidden = YES;
    _inputGroup4.hidden = YES;
    
    _labelMeasurment1.text = name1;
    _labelUom1.text = [NSString stringWithFormat:@"(%@)", uom1];
    _textField1.text = @"";
    
    _labelMeasurment2.text = name2;
    _labelUom2.text = [NSString stringWithFormat:@"(%@)", uom2];
    _textField2.text = @"";
    
    CGRect frame = _inputGroup1.frame;
    _inputGroup1.frame = CGRectMake(INPUT_GROUP1_X2, frame.origin.y, frame.size.width, frame.size.height);
    frame = _inputGroup2.frame;
    _inputGroup2.frame = CGRectMake(INPUT_GROUP2_X2, frame.origin.y, frame.size.width, frame.size.height);
}

- (void) showThreeInputs:(NSString*)name1 uom1:(NSString*)uom1 name2:(NSString*)name2 uom2:(NSString*)uom2 name3:(NSString*)name3 uom3:(NSString*)uom3
{
    _inputGroup1.hidden = NO;
    _inputGroup2.hidden = NO;
    _inputGroup3.hidden = NO;
    _inputGroup4.hidden = YES;
    
    _labelMeasurment1.text = name1;
    _labelUom1.text = [NSString stringWithFormat:@" (%@)", uom1];
    _textField1.text = @"";
    
    _labelMeasurment2.text = name2;
    _labelUom2.text = [NSString stringWithFormat:@" (%@)", uom2];
    _textField2.text = @"";
    
    _labelMeasurment3.text = name3;
    _labelUom3.text = [NSString stringWithFormat:@" (%@)", uom3];
    _textField3.text = @"";
    
    CGRect frame = _inputGroup1.frame;
    _inputGroup1.frame = CGRectMake(INPUT_GROUP1_X3, frame.origin.y, frame.size.width, frame.size.height);
    frame = _inputGroup2.frame;
    _inputGroup2.frame = CGRectMake(INPUT_GROUP2_X3, frame.origin.y, frame.size.width, frame.size.height);
    frame = _inputGroup3.frame;
    _inputGroup3.frame = CGRectMake(INPUT_GROUP3_X3, frame.origin.y, frame.size.width, frame.size.height);
}

- (void) showFourInputs:(NSString*)name1 uom1:(NSString*)uom1 name2:(NSString*)name2 uom2:(NSString*)uom2 name3:(NSString*)name3 uom3:(NSString*)uom3 name4:(NSString*)name4 uom4:(NSString*)uom4
{
    _inputGroup1.hidden = NO;
    _inputGroup2.hidden = NO;
    _inputGroup3.hidden = NO;
    _inputGroup4.hidden = NO;
    
    _labelMeasurment1.text = name1;
    _labelUom1.text = [NSString stringWithFormat:@" (%@)", uom1];
    _textField1.text = @"";
    
    _labelMeasurment2.text = name2;
    _labelUom2.text = [NSString stringWithFormat:@" (%@)", uom2];
    _textField2.text = @"";
    
    _labelMeasurment3.text = name3;
    _labelUom3.text = [NSString stringWithFormat:@" (%@)", uom3];
    _textField3.text = @"";
    
    _labelMeasurment4.text = name4;
    _labelUom4.text = [NSString stringWithFormat:@" (%@)", uom4];
    _textField4.text = @"";
    
    CGRect frame = _inputGroup1.frame;
    _inputGroup1.frame = CGRectMake(INPUT_GROUP1_X4, frame.origin.y, frame.size.width, frame.size.height);
    frame = _inputGroup2.frame;
    _inputGroup2.frame = CGRectMake(INPUT_GROUP2_X4, frame.origin.y, frame.size.width, frame.size.height);
    frame = _inputGroup3.frame;
    _inputGroup3.frame = CGRectMake(INPUT_GROUP3_X4, frame.origin.y, frame.size.width, frame.size.height);
}

- (void) adjustLabels:(UILabel*)labelName labelUom:(UILabel*)labelUom withOffset:(CGFloat)offsetX
{
    CGRect frame = labelName.frame;
    labelName.frame = CGRectMake(INPUT_NAME_X + offsetX, frame.origin.y, frame.size.width, frame.size.height);
    frame = labelName.frame;
    labelUom.frame = CGRectMake(INPUT_UOM_X + offsetX, frame.origin.y, frame.size.width, frame.size.height);
}

#pragma mark Input validation

- (BOOL) validateAllInput
{
    // Make sure all 4 validateInputX methods are called so that border color updates.
    _isValid1 = [self validateInput1];
    if (_isValid1) {
        
        _isValid2 = [self validateInput2];
        if (_isValid2) {
            
            
            _isValid3 = [self validateInput3];
            if (_isValid3) {
                
                _isValid4 = [self validateInput4];
                if (!_isValid4) {
                    // Set focus to input field 4
                    [_textField4 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
                }
                
                
            }else {
                // Set focus to input field 3
                [_textField3 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
        }
        else {
            // Set focus to input field 2
            [_textField2 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
        }
    }
    else {
        // Set focus to input field 1
        [_textField1 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
    }
    
    BOOL isValid = (_isValid1 && _isValid2 && _isValid3 && _isValid4);
    
    if(isValid){
        isValid = [self showInvalidDateIfNeeded:false];
    }
    
    
    return isValid;
}

- (BOOL) validateInput1
{
    BOOL isValid = [self validateInput1Text:_textField1.text];
    _textField1.layer.borderColor = isValid ? [[UIColor clearColor] CGColor] : [[UIColor redColor] CGColor];
    
    return isValid;
}

- (BOOL) validateInput1Text:(NSString*)text
{
    BOOL isValid = NO;
    
    _value1 = nil;
    
    if (text.length < 1) {
        return YES;
    }
    
    switch (_measurementType) {
        case CIMeasurementTypeBloodSugar:
        case CIMeasurementTypeWeight:
        case CIMeasurementTypeTemperature:
            isValid = YES;
            break;
            
        case CIMeasurementTypeBloodPressure:
            _value1 = [self textToNumber:text min:MIN_MMHG max:MAX_MMHG decimalPlaces:0];
            isValid = (_value1 != nil);
            break;

        case CIMeasurementTypeOxygen:
            _value1 = [self textToNumber:text min:MIN_SPO2 max:MAX_SPO2 decimalPlaces:1];
            isValid = (_value1 != nil);
            break;
            
        case CIMeasurementTypePeakFlow:
            
            if (text.length > 0){
                _value1 = [self textToNumber:text min:MIN_LMIN_PEF max:MAX_LMIN_PEF decimalPlaces:0];
                isValid = (_value1 != nil);
                
            }else{
                isValid = YES;
            }
            
            break;
        case CIMeasurementTypePedometer:
            _value1 = [self textToNumber:text min:MIN_WALK_STEPS max:MAX_WALK_STEPS decimalPlaces:0];
            isValid = (_value1 != nil);
            _nextButton.enabled  = true;
            break;
            
        default:
            break;
    }
    
    [self showInvalidRangeError:isValid forInputNum:1];
    
    
    
    
    return isValid;
}

- (BOOL) validateInput2
{
    BOOL isValid = [self validateInput2Text:_textField2.text];
    _textField2.layer.borderColor = isValid ? [[UIColor clearColor] CGColor] : [[UIColor redColor] CGColor];
        
    return isValid;
}

- (BOOL) validateInput2Text:(NSString*)text
{
    BOOL isValid = NO;
    
    _value2 = nil;
    
    if (text.length < 1) {
        return YES;
    }
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            _value2 = [self textToNumber:text min:_minValueAllowed max:_maxValueAllowed decimalPlaces:_decimalPlacesAllowed];
            //_value2 = [self textToNumber:text min:MIN_LBS max:MAX_LBS decimalPlaces:1];
            isValid = (_value2 != nil);
            break;
            
        case CIMeasurementTypeBloodPressure:
            _value2 = [self textToNumber:text min:MIN_MMHG max:MAX_MMHG decimalPlaces:0];
            isValid = (_value2 != nil);
            break;
            
        case CIMeasurementTypeBloodSugar:
            _value2 = [self textToNumber:text min:_minValueAllowed max:_maxValueAllowed decimalPlaces:_decimalPlacesAllowed];
            //_value2 = [self textToNumber:text min:MIN_MGDL max:MAX_MGDL decimalPlaces:0];
            isValid = (_value2 != nil);
            break;
            
        case CIMeasurementTypeOxygen:
            if (text.length > 0) {
                _value2 = [self textToNumber:text min:MIN_BPM max:MAX_BPM decimalPlaces:0];
                isValid = (_value2 != nil);
            }
            else {
                isValid = YES; // Pulse can be omitted
            }
            break;
            
        case CIMeasurementTypeTemperature:
            _value2 = [self textToNumber:text min:_minValueAllowed max:_maxValueAllowed decimalPlaces:_decimalPlacesAllowed];
            //_value2 = [self textToNumber:text min:MIN_TEMP_F max:MAX_TEMP_F decimalPlaces:2];
            isValid = (_value2 != nil);
            break;
            
        case CIMeasurementTypePeakFlow:
            
            if (text.length > 0){
                _value2 = [self textToNumber:text min:MIN_LMIN_FEV1 max:MAX_LMIN_FEV1 decimalPlaces:2];
                isValid = (_value2 != nil);

            }else{
                isValid = YES;
            }
            
            break;
            
        case CIMeasurementTypePedometer:
            _nextButton.enabled = true;

            if(text.length > 0){
                _value2 = [self textToNumber:text min:MIN_RUN_STEPS max:MAX_RUN_STEPS decimalPlaces:0];
                isValid = (_value2 != nil);
            }else{
                isValid = YES;
            }
            
            break;
            
        default:
            break;
    }
    
    [self showInvalidRangeError:isValid forInputNum:2];
    
    return isValid;
}

- (BOOL) validateInput3
{
    BOOL isValid = [self validateInput3Text:_textField3.text];
    _textField3.layer.borderColor = isValid ? [[UIColor clearColor] CGColor] : [[UIColor redColor] CGColor];
    
    return isValid;
}

- (BOOL) validateInput3Text:(NSString*)text
{
    BOOL isValid = NO;
    
    _value3 = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        case CIMeasurementTypeBloodSugar:
        case CIMeasurementTypeOxygen:
        case CIMeasurementTypeTemperature:
        case CIMeasurementTypePedometer:
            isValid = YES;
            break;
            
        case CIMeasurementTypeBloodPressure:
            if (text.length > 0) {
                _value3 = [self textToNumber:text min:MIN_BPM max:MAX_BPM decimalPlaces:0];
                isValid = (_value3 != nil);
            }
            else {
                isValid = YES; // Pulse can be omitted
            }
            break;
            
        case CIMeasurementTypePeakFlow:
            
            if(text.length > 0){
                _value3 = [self textToNumber:text min:MIN_FVC max:MAX_FVC decimalPlaces:2];
                isValid = (_value3 != nil);
            }else{
                isValid = YES;
            }
            
            
            break;

            
        default:
            break;
    }
    
    [self showInvalidRangeError:isValid forInputNum:3];
    
    return isValid;
}

- (BOOL) validateInput4
{
    BOOL isValid = [self validateInput4Text:_textField4.text];
    _textField4.layer.borderColor = isValid ? [[UIColor clearColor] CGColor] : [[UIColor redColor] CGColor];
    
    return isValid;
}

-(void)autoCalculatePeakFlowRatio {
    
    //Special for peak flow, set value if know for others
    if (_value2 != nil && _value3 != nil && _measurementType == CIMeasurementTypePeakFlow){
        
        _value4 = [[NSNumber alloc] initWithDouble:((_value2.floatValue / _value3.floatValue) * 100)];
        
        self.textField4.text = [NSString stringWithFormat:@"%.2f", _value4.floatValue];
        
    }
    
}

- (BOOL) validateInput4Text:(NSString*)text
{
    BOOL isValid = NO;
    
    _value4 = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        case CIMeasurementTypeBloodSugar:
        case CIMeasurementTypeOxygen:
        case CIMeasurementTypeTemperature:
        case CIMeasurementTypeBloodPressure:
        case CIMeasurementTypePedometer:
            isValid = YES;
            break;
            
        case CIMeasurementTypePeakFlow:
            
            if(text.length > 0){
                _value4 = [self textToNumber:text min:MIN_FEV1_FVC_RATIO max:MAX_FEV1_FVC_RATIO decimalPlaces:2];
                isValid = (_value4 != nil);
            }else{
                
                [self autoCalculatePeakFlowRatio];
                
                isValid = YES;
            }
            
            break;
            
        default:
            break;
    }
    
    [self showInvalidRangeError:isValid forInputNum:4];
    
    return isValid;
}

// This will return nil if text is not a valid number
- (NSNumber*) textToNumber:(NSString*)text min:(double)minValue max:(double)maxValue decimalPlaces:(int)decimalPlaces
{
    
    NSLocale *currentLocale = [NSLocale currentLocale];  // get the current locale.
    
    NSString *countryCode = [currentLocale objectForKey:NSLocaleCountryCode];
    if ([countryCode isEqualToString:@"ES"]) {
        [_formatter setLocale:[NSLocale localeWithLocaleIdentifier:@"ES"]];
        [_formatter setPositiveFormat:@"0.0"];
        [_formatter setMaximumFractionDigits:decimalPlaces];
        [_formatter setMinimum:[NSNumber numberWithDouble:minValue]];
        [_formatter setMaximum:[NSNumber numberWithDouble:maxValue]];
        [_formatter setDecimalSeparator:@"."];
        [_formatter setLenient:YES];
    }
    else
    {
        [_formatter setMaximumFractionDigits:decimalPlaces];
        [_formatter setMinimum:[NSNumber numberWithDouble:minValue]];
        [_formatter setMaximum:[NSNumber numberWithDouble:maxValue]];
    }
   
    return [_formatter numberFromString: text];
}

-(BOOL)showInvalidDateIfNeeded:(BOOL)force {
    
    if(_measurementType == CIMeasurementTypePedometer){
        [self refreshCustomTimeButton];
//        _labelErrorMessage.text = [NSString stringWithFormat:@"Dates can not be today or in the future for pedometer entries."];
//        _labelErrorMessage.textColor = [UIColor redColor];
//
//        if(force){
//            _labelErrorMessage.hidden = NO;
//            return NO;
//        }
//        
//        if(self.customTime || (!_value1 && !_value2) || (!_value1 && _textField2.isFirstResponder)){
//            _labelErrorMessage.hidden = YES;
//            return YES;
//        }else{
//            _labelErrorMessage.hidden = NO;
//            return NO;
//        }
        
    }
    
    return YES;
    
    
    
}

- (void) showInvalidRangeError:(BOOL)isValid forInputNum:(int)inputNum
{
    BOOL hidden = YES;
    double minRange = 0;
    double maxRange = 0;
    
    if (!isValid) {
        switch (_measurementType) {
            case CIMeasurementTypeWeight:
                if (inputNum == 2) {
                    minRange = _minValueAllowed;        // MIN_LBS;
                    maxRange = _maxValueAllowed;        // MAX_LBS;
                    hidden = NO;
                }
                break;
                
            case CIMeasurementTypeBloodPressure:
                hidden = NO;
                if (inputNum == 3) {
                    minRange = MIN_BPM;
                    maxRange = MAX_BPM;
                }
                else {
                    minRange = MIN_MMHG;
                    maxRange = MAX_MMHG;
                }
                break;
                
            case CIMeasurementTypeBloodSugar:
                if (inputNum == 2) {
                    minRange = _minValueAllowed;        // MIN_MGDL;
                    maxRange = _maxValueAllowed;        // MAX_MGDL;
                    hidden = NO;
                    if (self.unitSelection.selectedSegmentIndex == 1) {     // mmol/L range different from mg/dL
                        minRange = 1;
                        maxRange = 34;
                    }
                }
                break;
                
            case CIMeasurementTypeOxygen:
                if (inputNum == 1) {
                    minRange = MIN_SPO2;
                    maxRange = MAX_SPO2;
                    hidden = NO;
                }
                else if (inputNum == 2) {
                    minRange = MIN_BPM;
                    maxRange = MAX_BPM;
                    hidden = NO;
                }
                break;
                
            case CIMeasurementTypeTemperature:
                if (inputNum == 2) {
                    minRange = _minValueAllowed;        // MIN_TEMP_F;
                    maxRange = _maxValueAllowed;        // MAX_TEMP_F;
                    hidden = NO;
                    if (self.unitSelection.selectedSegmentIndex == 1) {     // Celsius range different from F
                        minRange = 30;
                        maxRange = 50;
                    }
                }
                break;
                
            case CIMeasurementTypePeakFlow:
                if (inputNum == 1) {
                    minRange = MIN_LMIN_PEF;
                    maxRange = MAX_LMIN_PEF;
                    hidden = NO;
                }
                else if (inputNum == 2) {
                    minRange = MIN_LMIN_FEV1;
                    maxRange = MAX_LMIN_FEV1;
                    hidden = NO;
                }else if (inputNum == 3) {
                    minRange = MIN_FVC;
                    maxRange = MAX_FVC;
                    hidden = NO;
                }else if (inputNum == 4) {
                    minRange = MIN_FEV1_FVC_RATIO;
                    maxRange = MAX_FEV1_FVC_RATIO;
                    hidden = NO;
                }
                break;
            case CIMeasurementTypePedometer:
                if (inputNum == 1) {
                    minRange = MIN_WALK_STEPS;
                    maxRange = MAX_WALK_STEPS;
                    hidden = NO;
                }
                else if (inputNum == 2) {
                    minRange = MIN_RUN_STEPS;
                    maxRange = MAX_RUN_STEPS;
                    hidden = NO;
                }
                break;
                
            default:
                break;
        }
        
        if (!hidden) {
            _labelErrorMessage.text = [NSString stringWithFormat:NSLocalizedString(@"Values in red must fall between [%g-%g]. Please check the numbers entered and try again.", nil), minRange, maxRange];
            _labelErrorMessage.textColor = [UIColor redColor];
        }
    }
    
    [_labelErrorMessage setHidden:hidden];
}
#pragma mark UITextFieldDelegate


- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
    DLog(@"string: %@ (length: %d)", string, string.length);
    
    // Prevent crashing undo bug – see note here:
    // http://stackoverflow.com/questions/433337/set-the-maximum-character-length-of-a-uitextfield
    // Not sure if this sanity check is still needed in iOS8...
    if (range.length + range.location > textField.text.length)
    {
        return NO;
    }
    
    if (string.length < 1 || [string isEqualToString:@"\n"]) {
        // Handle the Next/Done button, back space, undo, etc.
        return YES;
    }
    
    int inputFieldNumber = textField.tag;
    int maxChars = 0;
    int maxDecimalChars = 0;
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            if (inputFieldNumber == 2) {
                maxChars = MAX_LEN_LBS;
                //maxDecimalChars = NUM_DECIMAL_LBS;
                maxDecimalChars = _decimalPlacesAllowed;
            }
            else {
                return NO;
            }
            break;
            
        case CIMeasurementTypeBloodPressure:
            if (inputFieldNumber == 1 || inputFieldNumber == 2) {
                maxChars = MAX_LEN_MMHG;
                maxDecimalChars = NUM_DECIMAL_MMHG;
            }
            else {
                maxChars = MAX_LEN_BPM;
                maxDecimalChars = NUM_DECIMAL_BPM;
            }
            break;
          
        case CIMeasurementTypeBloodSugar:
            if (inputFieldNumber == 2) {
                maxChars = MAX_LEN_MGDL;
                //maxDecimalChars = NUM_DECIMAL_MGDL;
                maxDecimalChars = _decimalPlacesAllowed;
            }
            else {
                return NO;
            }
            break;
            
        case CIMeasurementTypeOxygen:
            if (inputFieldNumber == 1) {
                maxChars = MAX_LEN_SPO2;
                maxDecimalChars = NUM_DECIMAL_SPO2;
            }
            else if (inputFieldNumber == 2) {
                maxChars = MAX_LEN_BPM;
                maxDecimalChars = NUM_DECIMAL_BPM;
            }
            else {
                return NO;
            }
            break;
            
        case CIMeasurementTypeTemperature:
            if (inputFieldNumber == 2) {
                maxChars = MAX_LEN_TEMP_F;
                maxDecimalChars = _decimalPlacesAllowed;
            }
            else {
                return NO;
            }
            break;
            
        case CIMeasurementTypePeakFlow:
            if (inputFieldNumber == 1) {
                maxChars = MAX_LEN_PEF;
                maxDecimalChars = NUM_DECIMAL_PEF;
            }
            else if (inputFieldNumber == 2) {
                maxChars = MAX_LEN_FEV1;
                maxDecimalChars = NUM_DECIMAL_FEV1;
            }else if (inputFieldNumber == 3) {
                maxChars = MAX_LEN_FVC;
                maxDecimalChars = NUM_DECIMAL_FVC;
            }else if (inputFieldNumber == 4) {
                maxChars = MAX_LEN_FEV1_FVC_RATIO;
                maxDecimalChars = NUM_DECIMAL_FEV1_FVC_RATIO;
            }
            else {
                return NO;
            }
            break;
        case CIMeasurementTypePedometer:
            if (inputFieldNumber == 1) {
                maxChars = MAX_WALK_STEPS;
                maxDecimalChars = NUM_DECIMAL_WALK_STEPS;
            }
            else if (inputFieldNumber == 2) {
                maxChars = MAX_RUN_STEPS;
                maxDecimalChars = NUM_DECIMAL_RUN_STEPS;
            }
            else {
                return NO;
            }
            break;
            
        default:
            break;
    }

    // Allow only valid characters
    NSString *str = string;
    NSCharacterSet *charSet = (maxDecimalChars > 0) ? _decimalCharSet : _integerCharSet;
    if ([[str stringByTrimmingCharactersInSet:charSet] isEqualToString:@""]) {
        // Replacement string is valid.
        NSString *newText = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if ([newText containsString:@"."]) {
            NSArray* parts = [newText componentsSeparatedByString:@"."];
            if (parts.count > 2) {
                return NO; // Already have a decimal point.
            }
            NSString* whole = [parts objectAtIndex:0];
            NSString* frac = [parts objectAtIndex:1];
            if (whole.length <= maxChars && frac.length <= maxDecimalChars) {
                textField.text = newText;
                [self inputValueChanged:textField];
            }
        }
        else if (newText.length <= maxChars) {
            textField.text = newText;
            [self inputValueChanged:textField];
        }
    }

    return NO;
}

#pragma mark Editing event

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    // Input field gained focus
    // Validate other fields before allowing editing here
    [self validateAllInput];
}

- (IBAction)inputValueChanged:(id)sender
{
    UITextField* textField = sender;
    textField.layer.borderColor = [[UIColor clearColor] CGColor];
    _nextButton.enabled = [self canSave];
    if (!_labelErrorMessage.hidden) {
        [_labelErrorMessage setHidden:YES];
    }
}

- (IBAction)editingDidEndOnExit:(id)sender
{
    UITextField* textField = sender;
    int inputFieldNumber = textField.tag;
    DLog(@"textField: %d (value: %@)", inputFieldNumber, textField.text);
    
    BOOL isValid = NO;
    switch (inputFieldNumber) {
        case 1:
            isValid = [self validateInput1];
            _isValid1 = isValid;
            break;
            
        case 2:
            isValid = [self validateInput2];
            _isValid2 = isValid;
            break;
            
        case 3:
            isValid = [self validateInput3];
            _isValid3 = isValid;
            break;
        case 4:
            isValid = [self validateInput4];
            _isValid4 = isValid;
            break;
            
        default:
            break;
    }
    
    // Don't if input for this field is not valid
    if (!isValid) {
        [textField performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
        return;
    }
    
    BOOL canSave = (_isValid1 && _isValid2 && _isValid3);
    
    if (canSave) {
        canSave = [self canSave];
    }

    _nextButton.enabled = canSave;
    
    
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        case CIMeasurementTypeBloodSugar:
        case CIMeasurementTypeTemperature:
            [self tryGoNextStep:textField];
            break;
            
        case CIMeasurementTypeBloodPressure:
            if (inputFieldNumber == 3) {
                [self tryGoNextStep:textField];
            }
            else {
                [textField resignFirstResponder];
                if (inputFieldNumber == 2) {
                    [_textField3 becomeFirstResponder];
                }
                else {
                    [_textField2 becomeFirstResponder];
                }
            }
            break;
            
        case CIMeasurementTypeOxygen:
        case CIMeasurementTypePedometer:
            if (inputFieldNumber == 2) {
                [self tryGoNextStep:textField];
            }
            else {
                [textField resignFirstResponder];
                [_textField2 becomeFirstResponder];
            }
            break;

        case CIMeasurementTypePeakFlow:
            if (inputFieldNumber == 4) {
                
                [self tryGoNextStep:textField];
                
            } else {
                [textField resignFirstResponder];
                if (inputFieldNumber == 2) {
                    [_textField3 becomeFirstResponder];
                }
                else if (inputFieldNumber == 3) {
                    [_textField4 becomeFirstResponder];
                }else {
                    [_textField2 becomeFirstResponder];
                }
                
            }
            break;

        default:
            break;
    }
}

- (BOOL) canSave
{
    BOOL canSave = NO;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        case CIMeasurementTypeBloodSugar:
        case CIMeasurementTypeTemperature:
            canSave = (_textField2.text.length > 0);
            break;
            
        case CIMeasurementTypeOxygen:
            canSave = (_textField1.text.length > 0);
            break;
            
        case CIMeasurementTypeBloodPressure:
            canSave = (_textField1.text.length > 0 && _textField2.text.length > 0);
            break;
        case CIMeasurementTypePeakFlow:
            canSave = (_textField1.text.length > 0 || _textField2.text.length > 0 || _textField3.text.length > 0 || _textField4.text.length > 0);
            break;
        case CIMeasurementTypePedometer:
            canSave = (_textField1.text.length > 0 || _textField2.text.length > 0 );
            
            if(canSave){
                
                canSave = self.customTime != nil;
                
            }
            
            
            
            break;
            
//        case CIMeasurementTypeBloodPressure:
//            canSave = (_textField1.text.length > 0 && _textField2.text.length > 0 && _textField3.text.length > 0);
//            break;
            
        default:
            break;
    }
    
    return canSave;
}

- (void) setFocusLastOrEmptyField
{
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        case CIMeasurementTypeBloodSugar:
        case CIMeasurementTypeTemperature:
            [_textField2 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            break;
            
        case CIMeasurementTypeOxygen:
        case CIMeasurementTypePedometer:
        
            if (_textField1.text.length < 1) {
                [_textField1 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            else {
                [_textField2 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            break;
            
        case CIMeasurementTypePeakFlow:
            
            if (_textField1.text.length < 1) {
                [_textField1 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            else if (_textField2.text.length < 1) {
                [_textField2 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            else if (_textField3.text.length < 1) {
                [_textField3 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            else {
                [_textField4 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            break;
            
        case CIMeasurementTypeBloodPressure:
            if (_textField1.text.length < 1) {
                [_textField1 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            else if (_textField2.text.length < 1) {
                [_textField2 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            else {
                [_textField3 performSelectorOnMainThread:@selector(becomeFirstResponder) withObject:nil waitUntilDone:0.0];
            }
            break;
            
        default:
            break;
    }
}

- (void)tryGoNextStep:(UITextField*)textField
{
    if (_nextButton.isEnabled) {
        [self onNextStep:textField];
    }
    else {
        [self setFocusLastOrEmptyField];
    }
}

- (IBAction) onSetCustomTime:(UIButton*)sender
{
	/*
	 Stop any imput from other sources
	 */
	if([self.view endEditing:NO])
	{
		self.timePopover = [[TimePopover alloc] initWithView:self.view frame:sender.frame time: self.customTime delegate:self];
        
        if (self.measurementType == CIMeasurementTypePedometer){
            
            [self.timePopover show:UIDatePickerModeDate];
            
        }else{
            
            [self.timePopover show:UIDatePickerModeDateAndTime];
            
        }
	
	}
}

-(BOOL)canUseTime:(NSDate *)date
{
    
    if(self.measurementType == CIMeasurementTypePedometer){
        
        BOOL today = [[NSCalendar currentCalendar] isDateInToday:date];
        BOOL inFuture = ([[NSDate date] compare:date] == NSOrderedAscending);
        
        return (!today && !inFuture);
        
    }
    
    return YES;
    
    
}

-(NSDate *)convertedDate:(NSDate *)date{
    
    if (self.measurementType == CIMeasurementTypePedometer){
        
        NSCalendar *calendar = [NSCalendar currentCalendar];
        NSDateComponents *comps = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:date];
        comps.hour = 23;
        comps.minute = 59;
        comps.second = 59;
        
        NSDate *newDate = [calendar dateFromComponents:comps];
        
        return  newDate;
        
    }
    
    return date;
    
}

- (void) timePopoverDidPickTime:(NSDate*)time
{
	self.timePopover = nil;
    
    time = [self convertedDate:time];
    
    if ([self canUseTime:time]){
        
        self.customTime = time;
        
        [self showInvalidDateIfNeeded:false];
        
        if(_measurementType == CIMeasurementTypePedometer){
            self.nextButton.enabled = [self canSave];
            NSDateFormatter* customTimeDateFormatter;
            customTimeDateFormatter = [[NSDateFormatter alloc] init];
            customTimeDateFormatter.dateStyle = NSDateFormatterShortStyle;
            customTimeDateFormatter.timeStyle = NSDateFormatterNoStyle;
            NSString* customTimeText = [customTimeDateFormatter stringFromDate:time];

            [self.customTimeButton setTitle:customTimeText forState:UIControlStateNormal];
        }
        
        DLog(@"CONVERTED TIME: %@", self.customTime);
        [self refreshCustomTimeButton];
    }else{
        
        [self showInvalidDateIfNeeded:true];
        
        DLog(@"USER CANT USE THIS TIME: %@", time);
    }
    
	
	
}

- (void) refreshCustomTimeButton
{
	static NSDateFormatter* customTimeDateFormatter;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^
	{
		customTimeDateFormatter = [[NSDateFormatter alloc] init];
		customTimeDateFormatter.dateStyle = NSDateFormatterShortStyle;
        
        if(self.measurementType == CIMeasurementTypePedometer){
            customTimeDateFormatter.timeStyle = NSDateFormatterNoStyle;
            NSString* customTimeText = [customTimeDateFormatter stringFromDate:[self yesterday]];
            [self.customTimeButton setTitle:customTimeText forState:UIControlStateNormal];
            self.customTime = [self yesterday];
            
        }else{
            customTimeDateFormatter.timeStyle = NSDateFormatterShortStyle;
            NSString* customTimeText = [customTimeDateFormatter stringFromDate:self.customTime];
            [self.customTimeButton setTitle:customTimeText forState:UIControlStateNormal];

        }
		
	});
	
}

-(NSDate *)yesterday
{
    NSCalendar *cal = [NSCalendar currentCalendar];
    NSDateComponents *components = [cal components:( NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond ) fromDate:[[NSDate alloc] init]];
    
    [components setHour:-[components hour]];
    [components setMinute:-[components minute]];
    [components setSecond:-[components second]];
    NSDate *today = [cal dateByAddingComponents:components toDate:[[NSDate alloc] init] options:0];
    [components setHour:-24];
    [components setMinute:0];
    [components setSecond:0];
    NSDate *yesterday = [cal dateByAddingComponents:components toDate: today options:0];
    
    return yesterday;

}

#pragma mark Go Back button event

- (IBAction)onGoBack:(id)sender
{
    _cancelledmeasurement = [[CIManualMeasurement alloc] init];
    
    NSDate* dateCaptured = self.customTime ? self.customTime : [NSDate date];
    

    _cancelledmeasurement.type = _measurementType;
    _cancelledmeasurement.value1 = -9999.99;
    _cancelledmeasurement.value2 = -9999.99;;
    _cancelledmeasurement.value3 = -9999.99;;
    _cancelledmeasurement.value4 = -9999.99;;
    _cancelledmeasurement.dateCaptured = dateCaptured;

    
    [self.delegate vitalSignInputControllerDidCancel:self];


}

#pragma mark Next Step button event

- (IBAction)onNextStep:(id)sender
{
    if (![self validateAllInput]) {
        return;
    }
    
    // Save the measurement values entered.
    double value1 = 0;
    double value2 = 0;
    double value3 = 0;
    double value4 = 0;
    switch (_measurementType) {
//        case CIMeasurementTypeWeight:
//        case CIMeasurementTypeBloodSugar:
//        case CIMeasurementTypeTemperature:
//            value1 = [_value2 doubleValue]; // Put value from 2nd (center) field in value1
//            break;

        case CIMeasurementTypeWeight:
            //value1 = [self getNormalizedWeightMeasurement];
            value1 = [UOMHelper getWeightValueInLB:_value2 unitIndex:self.unitSelection.selectedSegmentIndex];
            break;
            
        case CIMeasurementTypeBloodSugar:
            //value1 = [self getNormalizedGlucoseMeasurement];
            value1 = [UOMHelper getGlucoseValueInMgdl:_value2 unitIndex:self.unitSelection.selectedSegmentIndex];
            break;
            
        case CIMeasurementTypeTemperature:
            //value1 = [self getNormalizedTemperatureMeasurement];
            value1 = [UOMHelper getTemperatureValueInF:_value2 unitIndex:self.unitSelection.selectedSegmentIndex];
            break;

        case CIMeasurementTypePeakFlow:
            value1 = [_value1 doubleValue];
            value2 = [_value2 doubleValue];
            value3 = [_value3 doubleValue];
            value4 = [_value4 doubleValue];
            break;
            
        case CIMeasurementTypeOxygen:
        case CIMeasurementTypePedometer:
            value1 = [_value1 doubleValue];
            value2 = [_value2 doubleValue];
            break;
            
        case CIMeasurementTypeBloodPressure:
            value1 = [_value1 doubleValue];
            value2 = [_value2 doubleValue];
            value3 = [_value3 doubleValue];
            break;
            
        default:
            break;
    }
	
	NSDate* dateCaptured = self.customTime ? self.customTime : [NSDate date];
    
    if(_measurementType == CIMeasurementTypePedometer){
        
        dateCaptured = [self convertedDate:self.customTime];
        
        DLog(@"Converted to date: %@", dateCaptured);
        
        
    }

	CIManualMeasurement* measurement = [[CIManualMeasurement alloc] init];
	
	measurement.type = _measurementType;
	measurement.value1 = value1;
	measurement.value2 = value2;
	measurement.value3 = value3;
	measurement.value4 = value4;
	measurement.dateCaptured = dateCaptured;
	
    [_delegate vitalSignInputController:self didCompleteWithMeasurement:measurement];
}

@end


@implementation CIManualMeasurement
@end
