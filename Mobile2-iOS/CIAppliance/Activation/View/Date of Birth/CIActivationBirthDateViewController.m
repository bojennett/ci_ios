//
//  CIActivationBirthDateViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIActivationBirthDateViewController.h"
#import "CIActivationProcessingViewController.h"


#define MAX_LENGTH_LIMIT 2
#define YEAR_MAX_LENGTH_LIMIT 4


@interface CIActivationBirthDateViewController ()<UIAlertViewDelegate, CIActivationBirthDateViewDelegate>
{
    NSString *messageNoInternet;
    NSString *titleNoNetwork;
    NSString *errorMessageCredentialsMatch;
    NSString *errorSuggestion1CreditionalMatch;
    NSString *errorSuggestion2ActivationCodeFormst;

}
@end


@implementation CIActivationBirthDateViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.actionBirthDateView.delegate = self;
    [self.actionBirthDateView focus];
    
    [self ErrorStringValues];
}

- (void)viewWillAppear:(BOOL)animated
{
	[super viewWillAppear:animated];	
    [Flurry logEvent:@"Activation_Birth_Date"];
}

- (IBAction) onActivateButtonPressed:(id)sender
{
    [self activationBirthDateView:self.actionBirthDateView didCompleteWithBirthDate:self.actionBirthDateView.birthDate];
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

- (void) activationBirthDateView:(CIActivationBirthDateView *)view didCompleteWithBirthDate:(NSDate*)birthDate
{
    if(birthDate){
        [CIAppDelegate sharedDelegate].applianceManager.birthdate = birthDate;
        
        if([CIAppDelegate sharedDelegate].isConnectionAvailable){
            [self goProcessing];
        }
        else{
            [self AlertViewContorller:titleNoNetwork withTitile:messageNoInternet];
        }
    }
    else{
        //Frech Langauge Convert - Om Bhagwan
        [self AlertViewContorller:NSLocalizedString(@"Please enter a valid date and try again.", nil) withTitile:NSLocalizedString(@"Invalid Entry", nil)];
    }
}

- (void) goProcessing
{
	CIActivationProcessingViewController* processView = (CIActivationProcessingViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIActivationProcessingViewController"];
	
	// self.navigationController.viewControllers = [NSArray arrayWithObjects:processView, nil];
	[self.navigationController pushViewController:processView animated:NO];
}

-(void)AlertViewContorller:(NSString *)msg withTitile:(NSString *)title
{
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:title message:msg delegate:self cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles: nil];
    [alert show];
    
}

- (void) alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    [self.actionBirthDateView focus];
}



@end
