//
//  CINotificationConfigurationViewController.m
//  CIAppliance
//
//  Created by Oren Leavitt on 6/16/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import "CINotificationConfigurationViewController.h"
#import "CIActivationConfirmationViewController.h"

@interface CINotificationConfigurationViewController ()<UITextFieldDelegate, CITextFieldDelegate, UIAlertViewDelegate>

@property (weak, nonatomic) IBOutlet UISwitch *switchStartReminder;
@property (weak, nonatomic) IBOutlet UISwitch *switchCompletionReminder;
@property (weak, nonatomic) IBOutlet UISwitch *switchSilentPeriod;
@property (weak, nonatomic) IBOutlet CITextField *textStartReminderInterval;
@property (weak, nonatomic) IBOutlet CITextField *textCompletionReminderInterval;
@property (weak, nonatomic) IBOutlet UIDatePicker *timePickerSilentPeriodStart;
@property (weak, nonatomic) IBOutlet UIDatePicker *timePickerSilentPeriodEnd;

@end

@implementation CINotificationConfigurationViewController
{
    NSCharacterSet* _integerCharSet;
    UITextField* _errorTextField;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    _integerCharSet = [NSCharacterSet characterSetWithCharactersInString:@"0123456789"];
}

- (void) viewWillAppear:(BOOL)animated
{
    [Flurry logEvent:@"Notification_Configuration_Screen"];
    [self loadSettings];
}

- (void) loadSettings
{
    [self configureTextField:_textStartReminderInterval withText:[CISettings startReminderInterval]];
    [self configureTextField:_textCompletionReminderInterval withText:[CISettings completionReminderInterval]];
    
    NSDate *date = [CISettings silentPeriodStart];
    if (date) {
        _timePickerSilentPeriodStart.date = date;
    }
    
    date = [CISettings silentPeriodEnd];
    if (date) {
        _timePickerSilentPeriodEnd.date = date;
    }
    
    int notificationFlags = [CISettings notificationFlags];
    [_switchStartReminder setOn:(notificationFlags & CINotificationFlagsStartReminder)];
    [_switchCompletionReminder setOn:(notificationFlags & CINotificationFlagsCompletionReminder)];
    [_switchSilentPeriod setOn:(notificationFlags & CINotificationFlagsSilentPeriod)];
}

- (void) configureTextField:(UITextField *)textField withText:(NSString *)text
{
    textField.text = text;
    textField.delegate = self;
    textField.inputAssistantItem.trailingBarButtonGroups = @[];
    textField.inputAssistantItem.leadingBarButtonGroups = @[];
}

- (void) saveSettings
{
    if (_textStartReminderInterval.text.length > 0) {
        [CISettings setStartReminderInterval:_textStartReminderInterval.text];
    }
    
    if (_textCompletionReminderInterval.text.length > 0) {
        [CISettings setCompletionReminderInterval:_textCompletionReminderInterval.text];
    }
    
    [CISettings setSilentPeriodStart:_timePickerSilentPeriodStart.date];
    [CISettings setSilentPeriodEnd:_timePickerSilentPeriodEnd.date];
    
    int notificationFlags = [_switchStartReminder isOn] ? CINotificationFlagsStartReminder : 0;
    notificationFlags |= [_switchCompletionReminder isOn] ? CINotificationFlagsCompletionReminder : 0;
    notificationFlags |= [_switchSilentPeriod isOn] ? CINotificationFlagsSilentPeriod : 0;
    [CISettings setNotificationFlags:notificationFlags];
}

- (BOOL) validateSettings
{
    BOOL isReminderIntervalValid = YES;
    if ([_switchStartReminder isOn]) {
        _errorTextField = _textStartReminderInterval;
        if (_textStartReminderInterval.text.length > 0) {
            int intValue = _textStartReminderInterval.text.intValue;
            if (intValue < 1) {
                isReminderIntervalValid = NO;
            }
        }
        else {
            isReminderIntervalValid = NO;
        }
    }
    
    if (isReminderIntervalValid && [_switchCompletionReminder isOn]) {
        _errorTextField = _textCompletionReminderInterval;
        if (_textCompletionReminderInterval.text.length > 0) {
            int intValue = _textCompletionReminderInterval.text.intValue;
            if (intValue < 1) {
                isReminderIntervalValid = NO;
            }
        }
        else {
            isReminderIntervalValid = NO;
        }
    }
    
    if (!isReminderIntervalValid) {
        //Convert into french Langauge ---- Om Bhagwan
        UIAlertView* alert = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Invalid Entry", nil) message:NSLocalizedString(@"Reminder Interval must be greater than zero. Please try again.", nil) delegate:self cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
        [alert show];
        return NO;
    }
    
    return YES;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)onNextButton:(id)sender
{
    if (![self validateSettings]) {
        return;
    }
    
    [self saveSettings];
    
    [[CIAppDelegate sharedDelegate] showPeripheralSettings];
    
    if ([CIAppDelegate sharedDelegate].isReconfigurationMode) {
    }
    else {
        [self configureinitialsettings];
    }
    
}

-(void)configureinitialsettings
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:IHEALTH_VENDOR forKey:BP_MEASUREMENT];
    [defaults setObject:IHEALTH_VENDOR forKey:PULSEOX_MEASUREMENT];
    [defaults setObject:IHEALTH_VENDOR forKey:TEMPERATURE_MEASUREMENT];
    [defaults setObject:IHEALTH_VENDOR forKey:PEDOMETER_MEASUREMENT];
    [defaults setObject:GLOOKO_VENDOR forKey:BG_MEASUREMENT];
    [defaults setObject:MIR_VENDOR forKey:SPIRO_MEASUREMENT];
    [defaults setObject:IHEALTH_VENDOR forKey:WEIGHT_MEASUREMENT];
    [defaults synchronize];
    
}

- (void) onGoConfirmation
{
    CIActivationConfirmationViewController* confirmationView = (CIActivationConfirmationViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIActivationConfirmationViewController"];
    
    self.navigationController.viewControllers = [NSArray arrayWithObjects:confirmationView, nil];
}

#pragma mark UIAlertViewDelegate

- (void) alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    [_errorTextField becomeFirstResponder];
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
        [self trimLeadingZeroes:textField];
        return YES;
    }
    
    //int inputFieldNumber = textField.tag;
    int maxChars = 3;
    int maxDecimalChars = 0;
    
    
    // Allow only valid characters
    NSString *str = string;
    NSCharacterSet *charSet = _integerCharSet;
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
                //[self inputValueChanged:textField];
            }
        }
        else if (newText.length <= maxChars) {
            textField.text = newText;
            //[self inputValueChanged:textField];
        }
    }
    
    [self trimLeadingZeroes:textField];
    
    return NO;
}

- (void) trimLeadingZeroes:(UITextField *)textField
{
    if (textField.text.length > 0) {
        int intValue = textField.text.intValue;
        if (intValue > 0 && intValue < 1000) {
            textField.text = [NSString stringWithFormat:@"%d", intValue];
        }
        else {
            textField.text = @"";
        }
    }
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
