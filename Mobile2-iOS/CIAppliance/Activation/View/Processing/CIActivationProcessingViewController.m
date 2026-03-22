//
//  CIActivationProcessingViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//
#import "CIActivationCodeViewController.h"
#import "CIAppConfigurationViewController.h"
#import "CIActivationErrorViewController.h"
#import "CIActivationProcessingViewController.h"


@interface CIActivationProcessingViewController () <CIActivationErrorViewControllerDelegate>
{
    
    NSString *messageNoInternet;
    NSString *titleNoNetwork;
    NSString *errorMessageCredentialsMatch;
    NSString *errorSuggestion1CreditionalMatch;
    NSString *errorSuggestion2ActivationCodeFormst;
}
@end


@implementation CIActivationProcessingViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self activate];
    
    [self ErrorStringValues];
}

- (void) viewWillAppear:(BOOL)animated
{
    [Flurry logEvent:@"Activation_Processing"];    
}

- (void) activate
{
    [_label1 setHidden:NO];
    //Frech Langauge Convert - Om Bhagwan
    [_label2 setText:NSLocalizedString(@"Just a moment while the assignment", nil)];
    [_label3 setHidden:NO];

	// Check internet connection
    if([CIAppDelegate sharedDelegate].isConnectionAvailable)
	{
        CIApplianceManager* manager = [CIAppDelegate sharedDelegate].applianceManager;
		
        [manager activateDeviceWithCompletion:^(BOOL success, NSError *error)
		{
//			[self goRegistrationMatchError:[NSError errorWithDomain:@"TestTest" code:23 userInfo:@{@"reason" : @"TEST REASON"}]];
//			return;
//			
//			
            if(success)
			{                
                [SSKeychain deletePasswordForService:CACHE_ACTIVATION_BIRTHDATE account:KEYCHAIN_ACCOUNT];
                [self initializeAndGoConfiguration];
            }
            else
				[self goRegistrationMatchError:error];
        }];
    }
    else
	{
        UIAlertView* alert = [[UIAlertView alloc] initWithTitle:titleNoNetwork message:messageNoInternet delegate:nil cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
        [alert show];
        
        [self.navigationController popViewControllerAnimated:NO];
    }
}

#pragma mark - Navigation

- (void) initializeAndGoConfiguration
{
    [_label1 setHidden:YES];
    //Frech Langauge Convert - Om Bhagwan
    [_label2 setText:NSLocalizedString(@"Preparing for first time use. Please wait...", nil)];
    [_label3 setHidden:YES];
	
	dispatch_async(dispatch_get_main_queue(),
				   ^
	{
		[self goConfiguration];
	});
}
//Make Error Mehtod because this mesage had macrose value and does not change in localization value so we have take value in string ----- Om Bhagwan
-(void)ErrorStringValues
{
    messageNoInternet =  NSLocalizedString(@"Please check your internet connection and try again.\nIf you receive this message again, please contact support.",nil);
    titleNoNetwork = NSLocalizedString(@"No Network Connection",nil);
    errorMessageCredentialsMatch = NSLocalizedString(@"The system was unable to confirm Activation.",nil);
    errorSuggestion1CreditionalMatch = NSLocalizedString(@"Please check your Activation Code and re-enter your Birthdate.",nil);
    errorSuggestion2ActivationCodeFormst =  NSLocalizedString(@"If you receive this message again, please contact support.",nil);
    
}
- (void) goConfiguration
{
    CIAppConfigurationViewController* configurationView = (CIAppConfigurationViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIAppConfigurationViewController"];
    self.navigationController.viewControllers = [NSArray arrayWithObjects:configurationView, nil];
}

- (void) goRegistrationMatchError:(NSError*)error
{
	CIActivationErrorViewController* errorView = [[CIActivationErrorViewController alloc] initWithErrorInfo:@{KEY_CI_MESSAGE: errorMessageCredentialsMatch, KEY_SUGGESTION1: errorSuggestion1CreditionalMatch, KEY_SUGGESTION2: errorSuggestion2ActivationCodeFormst} error:error type:CIActivationErrorInvalidCredential];

    errorView.delegate = self;
    [self.navigationController pushViewController:errorView animated:NO];
}


- (void) activationErrorViewControllerDidRetryClicked:(CIActivationErrorViewController*) controller
{
	CIActivationCodeViewController* activateCodeView = (CIActivationCodeViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIActivationCodeViewController"];
	self.navigationController.viewControllers = [NSArray arrayWithObjects:activateCodeView, nil];
}



@end
