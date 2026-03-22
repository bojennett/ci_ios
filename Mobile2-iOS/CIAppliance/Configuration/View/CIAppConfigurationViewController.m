//
//  CIAppConfigurationViewController.m
//  CIAppliance
//
//  Created by Oren Leavitt on 6/15/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import "CIAppConfigurationViewController.h"

#import "CIAppliance-Swift.h"

#import "CIConfigurationViewController.h"
#import "CINotificationConfigurationViewController.h"


#define MAX_SESSION_NAME_LENGTH             20
#define MAX_ANSWER_DELIMITER_LENGTH         20
#define MAX_LIBRARY_NAME_LENGTH             20


@interface CIAppConfigurationViewController ()<UITextFieldDelegate, CITextFieldDelegate>

@property(nonatomic, strong) ConfigurationInteractor* configurationInteractor;

@property (weak, nonatomic) IBOutlet UIView *viewDashboardConfig;
@property (weak, nonatomic) IBOutlet UITextField *textSessionName;
@property (weak, nonatomic) IBOutlet UITextField *textLibraryUrl;
@property (weak, nonatomic) IBOutlet UITextField *textLibraryButtonTitle;
@property (weak, nonatomic) IBOutlet UITextField *textAnswerDelimiter;
@property (weak, nonatomic) IBOutlet UISwitch *switchShowUpcomingSessions;
@property (weak, nonatomic) IBOutlet UISwitch *switchShowMeasurements;
@property (weak, nonatomic) IBOutlet UISwitch *switchShowLibrary;
@property (weak, nonatomic) IBOutlet UISwitch *switchShowSessionStartTime;

@end


@implementation CIAppConfigurationViewController
{
    BOOL _showMeasurements;
}

- (void) awakeFromNib
{
	[super awakeFromNib];
	
	self.configurationInteractor = [CIAppDelegate sharedDelegate].applianceManager.configurationInteractor;
	
	[self.configurationInteractor retrievePatient:^(BOOL success, Patient* patient)
	{
		dispatch_async(dispatch_get_main_queue(),
					   ^
		{
			if(success)
			{
				NSAssert(patient, @"Patient should not be nil");
				
				/*
				 TODO: This persistency logic should be refactored
				 */
				[[CIAppDelegate sharedDelegate].applianceManager applyPatient:patient];
			}
		});
	}];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configureTextField:_textSessionName];
    [self configureTextField:_textAnswerDelimiter];
    [self configureTextField:_textLibraryButtonTitle];
    [self configureTextField:_textLibraryUrl];
}

- (void) configureTextField:(UITextField *)textField
{
    textField.delegate = self;
    textField.inputAssistantItem.trailingBarButtonGroups = @[];
    textField.inputAssistantItem.leadingBarButtonGroups = @[];
}

- (void) viewWillAppear:(BOOL)animated
{
    [Flurry logEvent:@"Dashboard_Configuration_Screen"];
    [self loadSettings];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) loadSettings
{
    _textSessionName.text = [CISettings sessionNameNoDefault];
    _textLibraryUrl.text = [CISettings configLibraryUrlNoDefault];
    _textLibraryButtonTitle.text = [CISettings libraryButtonTitleNoDefault];
    _textAnswerDelimiter.text = [CISettings answerDelimiter];
    
    int dashboardFlags = [CISettings dashboardFlags];
    [_switchShowUpcomingSessions setOn:(dashboardFlags & CIDashboardFlagsShowUpcomingSessions)];
    _showMeasurements = (dashboardFlags & CIDashboardFlagsShowMeasurements);
    [_switchShowMeasurements setOn:_showMeasurements];
    [_switchShowLibrary setOn:(dashboardFlags & CIDashboardFlagsShowLibrary)];
    [_switchShowSessionStartTime setOn:(dashboardFlags & CIDashboardFlagsShowSessionStartTime)];
}

- (void) saveSettings
{
    [CISettings setSessionName:_textSessionName.text];
    [CISettings setConfigLibraryUrl:_textLibraryUrl.text];
    [CISettings setLibraryButtonTitle:_textLibraryButtonTitle.text];
    [CISettings setAnswerDelimiter:_textAnswerDelimiter.text];
    
//    int dashboardFlags = [_switchShowUpcomingSessions isOn] ? CIDashboardFlagsShowUpcomingSessions : 0;
//    dashboardFlags |= [_switchShowMeasurements isOn] ? CIDashboardFlagsShowMeasurements : 0;
//    //dashboardFlags |= [_switchShowLibrary isOn] ? CIDashboardFlagsShowLibrary : 0;
//    BOOL libOn = [_switchShowLibrary isOn];
//    dashboardFlags |= 0;
//    dashboardFlags |= [_switchShowSessionStartTime isOn] ? CIDashboardFlagsShowSessionStartTime : 0;
//    [CISettings setDashboardFlags:dashboardFlags];
    
    int dashboardFlags = 0;
    int switchShowUpcomingSessionsDashboardFlag = [_switchShowUpcomingSessions isOn] ? CIDashboardFlagsShowUpcomingSessions : 0;
    dashboardFlags = switchShowUpcomingSessionsDashboardFlag;
    int switchShowMeasurementsDashboardFlag = [_switchShowMeasurements isOn] ? CIDashboardFlagsShowMeasurements : 0;
    dashboardFlags |= switchShowMeasurementsDashboardFlag;
    int switchShowLibraryDashboardFlag = [_switchShowLibrary isOn] ? CIDashboardFlagsShowLibrary : 0;
    dashboardFlags |= switchShowLibraryDashboardFlag;
    int switchShowSessionStartTimeDashboardFlag = [_switchShowSessionStartTime isOn] ? CIDashboardFlagsShowSessionStartTime : 0;
    dashboardFlags |= switchShowSessionStartTimeDashboardFlag;
    [CISettings setDashboardFlags:dashboardFlags];
    
    _showMeasurements = (dashboardFlags & CIDashboardFlagsShowMeasurements);
}

- (IBAction)OnNextButton:(id)sender
{
    [self saveSettings];
    
        [self onGoNotificationConfiguration];
    
//    // If no vitals, skip Vitals Configuration and go directly to Notification Configuration
//    if (_showMeasurements) {
//        [self onGoVitalsConfiguration];
//    }
//    else {
//        [self onGoNotificationConfiguration];
//    }
}

- (void) onGoNotificationConfiguration
{
    CINotificationConfigurationViewController* vc = (CINotificationConfigurationViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CINotificationConfigurationViewController"];
    
    self.navigationController.viewControllers = [NSArray arrayWithObjects:vc, nil];
}

//- (void) onGoVitalsConfiguration
//{
//    
//    CIConfigurationViewController* vc = (CIConfigurationViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIConfigurationViewController"];
//    
//    self.navigationController.viewControllers = [NSArray arrayWithObjects:vc, nil];
//}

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
    
    int maxChars = MAX_SESSION_NAME_LENGTH;
    int inputFieldNumber = textField.tag;
    
    switch (inputFieldNumber) {
        case 101: // Health Session name
            maxChars = MAX_SESSION_NAME_LENGTH;
            break;

        case 102: // Delimiter text
            maxChars = MAX_ANSWER_DELIMITER_LENGTH;
            break;

        case 103: // Library name
            maxChars = MAX_LIBRARY_NAME_LENGTH;
            break;
            
        case 104: // Library URL
        default:
            return YES; // No limit
    }
    
    NSUInteger newLength = [textField.text length] + [string length] - range.length;
    return newLength <= maxChars;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
