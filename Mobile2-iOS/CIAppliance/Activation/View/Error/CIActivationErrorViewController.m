//
//  CIActivationErrorViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIActivationErrorViewController.h"
#import "AFURLResponseSerialization.h"


@interface CIActivationErrorViewController ()

@property (nonatomic, retain) NSString* message;
@property (nonatomic, retain) NSString* suggestion1;
@property (nonatomic, retain) NSString* suggestion2;
@property(nonatomic, strong) NSError* error;

@end


@implementation CIActivationErrorViewController

- (id) initWithErrorInfo:(NSDictionary *)errorInfo error:(NSError*)error type:(CIActivationError)type
{
    self = [[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIActivationErrorViewController"];
    if(self)
	{
        _type = type;
        _message = [errorInfo objectForKey:KEY_CI_MESSAGE];
        _suggestion1 = [errorInfo objectForKey:KEY_SUGGESTION1];
        _suggestion2 = [errorInfo objectForKey:KEY_SUGGESTION2];

		self.error = error;
    }
    
    return self;
}

- (void) viewWillAppear:(BOOL)animated
{
    [self configElements];
    [Flurry logEvent:@"Activation_Error"];
}

- (void) configElements
{
    self.messageText.text = _message;
    self.suggestion1Text.text = _suggestion1;
    self.suggestion2Text.text = _suggestion2;
    self.retryButton.buttonStyle = CIButtonStyleOrange;
}

- (IBAction) onDetails
{
	/*
	 Show detailed error information
	 */
	NSString* title = [NSString stringWithFormat:@"%@, code %d", self.error.domain, self.error.code];
	
	NSString* additionalMessage = nil;
	id errorData = self.error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey];
	if([errorData isKindOfClass:[NSData class]])
	{
		additionalMessage = [[NSString alloc] initWithData:errorData encoding:NSASCIIStringEncoding];
	}
	if(!additionalMessage)
	{
		additionalMessage = [NSString stringWithFormat:@"%@", self.error.userInfo];
	}
	
	NSString* message = [NSString stringWithFormat:@"%@ - %@ - %@ - %@ - %@", self.error.localizedDescription, self.error.localizedFailureReason, self.error.localizedRecoveryOptions, self.error.localizedRecoverySuggestion, additionalMessage];

	UIAlertController* detailsController = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
	
	[detailsController addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
		[detailsController dismissViewControllerAnimated:YES completion:NULL];
	}]];
	
	[self presentViewController:detailsController animated:YES completion:NULL];
}

- (IBAction) onRetry:(id)sender
{
    [self.delegate activationErrorViewControllerDidRetryClicked:self];
}

@end
