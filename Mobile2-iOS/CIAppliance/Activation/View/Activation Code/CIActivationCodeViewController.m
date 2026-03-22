//
//  CIActivationCodeViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIActivationCodeViewController.h"
#import "CIActivationErrorViewController.h"
#define POPOVER_WIDTH 300
#define POPOVER_HEIGHT 250

@interface CIActivationCodeViewController () <UITextFieldDelegate, UIAlertViewDelegate, CIActivationErrorViewControllerDelegate>

@end

@implementation CIActivationCodeViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	
	CIAppDelegate* delegate = [CIAppDelegate sharedDelegate];
	CIApplianceManager* manager = delegate.applianceManager;
	self.activationCodeView.code = [manager appliedActivationCode];//an activation code that was applied previously, if there was any
}

- (void)viewWillAppear:(BOOL)animated
{
	[super viewWillAppear:animated];
	
	[self.activationCodeView.codeField becomeFirstResponder];
    [Flurry logEvent:@"Activation_Code"];
}

- (IBAction) onNextButtonPressed:(id)sender
{
	[self completeWithCode:self.activationCodeView.code];
}

- (void) completeWithCode:(NSString *)code
{
	if(code.length == 0)
	{
        //Frech Langauge Convert - Om Bhagwan
		UIAlertView* alert = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Invalid Entry", nil) message:NSLocalizedString(@"Please enter a valid activation code and try again.", nil) delegate:self cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
		[alert show];
	}
	else
	{
		/*
		 Some code has been keyed in. Try to apply it and go to the next screen
		 */
		self.nextButton.enabled = NO;
		
		NSDictionary *params =
		[NSDictionary dictionaryWithObjectsAndKeys:code, // Parameter Value
		 @"Activation code", // Parameter Name
		 nil];
		
		CIAppDelegate* delegate = [CIAppDelegate sharedDelegate];
		CIApplianceManager* manager = delegate.applianceManager;
		
		[manager applyActivationCode:code withCompletion:
		 ^
		 {
			 dispatch_async(dispatch_get_main_queue(),
							^
							{
								self.nextButton.enabled = YES;
								
								[Flurry logEvent:@"Activation_Entered" withParameters:params];
								[self goNext];
							});
		 }];
	}
}

- (void) alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
//	[self.activationCodeView focus];
}

- (void) goNext
{
    [self performSegueWithIdentifier:@"ShowActivationBirthDate" sender:self];
}

- (void) activationErrorViewControllerDidRetryClicked:(CIActivationErrorViewController*) controller
{
     [self.navigationController popViewControllerAnimated:NO];
}

#pragma mark - UIPickerViewDataSource

- (NSInteger) numberOfComponentsInPickerView:(UIPickerView *)pickerView
{
    return 4;
}

- (NSInteger) pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component
{
    return 10;
}

@end
