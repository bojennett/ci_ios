//
//  CIActivationConfirmationViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIActivationConfirmationViewController.h"
#import "CIAppliance-Swift.h"


@interface CIActivationConfirmationViewController ()

@property (nonatomic, strong) IBOutlet UILabel* firstnameLabel;

@end


@implementation CIActivationConfirmationViewController

- (void) viewWillAppear:(BOOL)animated
{
    CIConnectionInfo* connectionInfo = [[CIAppDelegate sharedDelegate].applianceManager getConnectionInfo];
	
	NSString* firstName = connectionInfo.patient.firstName;
	if(firstName)
		self.firstnameLabel.text = [NSString stringWithFormat:@"%@,", firstName];
	else
		self.firstnameLabel.text = nil;
    
    [Flurry logEvent:@"Activation_Confirmed"];
}

- (IBAction) onBegin:(id)sender
{
	if ([KKPasscodeLock sharedLock].isPasscodeRequired)
	{
		[[CIAppDelegate sharedDelegate] showMainViewWithPasscodeCheck];
	}
	else
	{
		[[CIAppDelegate sharedDelegate] showMainView];
	}
}

@end
