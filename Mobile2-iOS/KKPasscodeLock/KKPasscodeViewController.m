//
// Copyright 2011-2012 Kosher Penguin LLC 
// Created by Adar Porat (https://github.com/aporat) on 1/16/2012.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//		http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//

#import "KKPasscodeViewController.h"
#import "KKKeychain.h"
#import "KKPasscodeSettingsViewController.h"
#import "KKPasscodeLock.h"

#import <QuartzCore/QuartzCore.h>
#import <AudioToolbox/AudioToolbox.h>

#define MARGIN_TOP 64

typedef enum
{
    ConfirmTypePasscodeFail,
    ConfirmTypePasscodeFailClearData
}ConfirmType;

@interface KKPasscodeViewController(Private)<UIAlertViewDelegate>

- (UITextField*)passcodeTextField;
- (NSArray*)boxes;
- (UIView*)headerViewForTextField:(UITextField*)textField;
- (void)moveToNextTableView;
- (void)moveToPreviousTableView;
- (void)incrementFailedAttemptsLabel;

@end


@implementation KKPasscodeViewController
{
    BOOL _isClosing;
    UIAlertView* _lockoutAlert;
    UIView* _mainView;
}

@synthesize delegate = _delegate;
@synthesize mode = _mode;

static UIImage* emptyImage = nil;
static UIImage* filledImage = nil;

#define BUNDLE_NAME @"KKPasscodeLock.bundle"


#pragma mark -
#pragma mark UIViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    if (self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil]) {
        self.modalPresentationStyle = UIModalPresentationFormSheet;
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder
{
    if (self = [super initWithCoder:aDecoder]) {
        self.modalPresentationStyle = UIModalPresentationFormSheet;
    }
    return self;
}

+ (void)initialize
{
    if (self == [KKPasscodeViewController class])
	{
        emptyImage = [UIImage imageWithContentsOfFile:[[[self class] frameworkBundle] pathForResource:@"box_empty" ofType:@"png"]];
        filledImage = [UIImage imageWithContentsOfFile:[[[self class] frameworkBundle] pathForResource:@"box_filled" ofType:@"png"]];
	}
}

+ (NSBundle *)frameworkBundle {
    static NSBundle* frameworkBundle = nil;
    static dispatch_once_t predicate;
    dispatch_once(&predicate, ^{
        NSString* mainBundlePath = [[NSBundle mainBundle] resourcePath];
        NSString* frameworkBundlePath = [mainBundlePath stringByAppendingPathComponent:BUNDLE_NAME];
        frameworkBundle = [NSBundle bundleWithPath:frameworkBundlePath];
    });
    
    return frameworkBundle;
}

- (void)loadView
{
	[super loadView];
    [self.view setBackgroundColor:[UIColor clearColor]];
    CGRect mainViewFrame = self.view.bounds;
    mainViewFrame.origin.y = 20;
    mainViewFrame.size.height -= 20;
    _mainView = [[UIView alloc] initWithFrame:mainViewFrame];
    //[self setEdgesForExtendedLayout:UIRectEdgeNone];

//  UIColor* viewBg = [UIColor colorWithRed:0.898 green:0.898 blue:0.898 alpha:1];
    UIColor* viewBg = [UIColor whiteColor];
    [_mainView setBackgroundColor:viewBg];

	_enterPasscodeTableView = [[UITableView alloc] initWithFrame:_mainView.bounds style:UITableViewStyleGrouped];
	_enterPasscodeTableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
	_enterPasscodeTableView.delegate = self;
	_enterPasscodeTableView.dataSource = self;
	_enterPasscodeTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _enterPasscodeTableView.backgroundView = nil;
	_enterPasscodeTableView.backgroundColor = viewBg;
	[_mainView addSubview:_enterPasscodeTableView];
	
	_setPasscodeTableView = [[UITableView alloc] initWithFrame:_mainView.bounds style:UITableViewStyleGrouped];
	_setPasscodeTableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
	_setPasscodeTableView.delegate = self;
	_setPasscodeTableView.dataSource = self;
	_setPasscodeTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _setPasscodeTableView.backgroundView = nil;
	_setPasscodeTableView.backgroundColor = viewBg;
	[_mainView addSubview:_setPasscodeTableView];
	
	_confirmPasscodeTableView = [[UITableView alloc] initWithFrame:_mainView.bounds style:UITableViewStyleGrouped];
	_confirmPasscodeTableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
	_confirmPasscodeTableView.delegate = self;
	_confirmPasscodeTableView.dataSource = self;
	_confirmPasscodeTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _confirmPasscodeTableView.backgroundView = nil;
	_confirmPasscodeTableView.backgroundColor = viewBg;
	[_mainView addSubview:_confirmPasscodeTableView];
    
    [self.view addSubview:_mainView];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onAppDidBecomeActive:) name:UIApplicationDidBecomeActiveNotification object:nil];
    
    _userCanceled = NO;
    _lockoutAlert = nil;
}

- (UITextField *)createPasscodeTextField
{
    UITextField *textField = [[UITextField alloc] initWithFrame:CGRectMake(0.0, 0.0, 10.0, 10.0)];
    
    textField.delegate = self;
    //textField.keyboardAppearance = UIKeyboardAppearanceDark;
    textField.keyboardType = UIKeyboardTypeNumberPad;
    textField.hidden = YES;
    textField.inputAssistantItem.trailingBarButtonGroups = @[];
    textField.inputAssistantItem.leadingBarButtonGroups = @[];
    
    return textField;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onPasscodeUpdated:) name:NOTIFICATION_PASSCODE_UPDATED object:nil];
    
    _passcodeLockOn = (_mode == KKPasscodeModeAltCode) ? YES : [[KKKeychain getStringForKey:@"passcode_on"] isEqualToString:@"YES"];
    _eraseData = [[KKPasscodeLock sharedLock] eraseOption] && [[KKKeychain getStringForKey:@"erase_data_on"] isEqualToString:@"YES"];
    
    if (_textFields.count < 1) {
        
        _enterPasscodeTextField = [self createPasscodeTextField];
        _setPasscodeTextField = [self createPasscodeTextField];      
        _confirmPasscodeTextField = [self createPasscodeTextField];
        
        _tableViews = [[NSMutableArray alloc] init];
        _textFields = [[NSMutableArray alloc] init];
        _boxes = [[NSMutableArray alloc] init];
        
        if (_mode == KKPasscodeModeSet) {
            self.navigationItem.title = NSLocalizedString(@"Set Passcode", nil);
            
            if(!self.hideCancel){
                self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                                      target:self
                                                                                                      action:@selector(cancelButtonPressed:)];
            }
        } else if (_mode == KKPasscodeModeChange) {
            self.navigationItem.title = NSLocalizedString(@"Change Passcode", nil);
            self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                                  target:self
                                                                                                  action:@selector(cancelButtonPressed:)];
            
        } else if (_mode == KKPasscodeModeDisabled) {
            self.navigationItem.title = NSLocalizedString(@"Turn off Passcode", nil);
            self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                                  target:self
                                                                                                  action:@selector(cancelButtonPressed:)];
            
        } else {
            self.navigationItem.title = _passcodeLockOn ? NSLocalizedString(@"Enter Passcode", nil) : @"";
            if(!self.hideCancel){
                self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                                      target:self
                                                                                                      action:@selector(cancelButtonPressed:)];
            }
        }
        
        
        CGFloat boxesViewWidth = kPasscodeBoxesSpacing * kPasscodeBoxesCount;
        
        if (_mode == KKPasscodeModeSet || _mode == KKPasscodeModeChange) {
            if (_passcodeLockOn) {
                _enterPasscodeTableView.tableHeaderView = [self headerViewForTextField:_enterPasscodeTextField];
                [_tableViews addObject:_enterPasscodeTableView];
                [_textFields addObject:_enterPasscodeTextField];
                [_boxes addObject:[self boxes]];
                UIView *boxesView = [[UIView alloc] initWithFrame:CGRectMake(_mainView.bounds.size.width * 0.5 - boxesViewWidth * 0.5, MARGIN_TOP, boxesViewWidth, kPasscodeBoxHeight)];
                boxesView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
                for (int i = 0; i < [[_boxes lastObject] count]; i++) {
                    [boxesView addSubview:[[_boxes lastObject] objectAtIndex:i]];
                }
                [_enterPasscodeTableView.tableHeaderView addSubview:boxesView];
            }
            
            _setPasscodeTableView.tableHeaderView = [self headerViewForTextField:_setPasscodeTextField];
            
            [_tableViews addObject:_setPasscodeTableView];
            [_textFields addObject:_setPasscodeTextField];
            [_boxes addObject:[self boxes]];
            UIView *boxesView = [[UIView alloc] initWithFrame:CGRectMake(_mainView.bounds.size.width * 0.5 - boxesViewWidth * 0.5, MARGIN_TOP, boxesViewWidth, kPasscodeBoxHeight)];
            boxesView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
            for (int i = 0; i < [[_boxes lastObject] count]; i++) {
                [boxesView addSubview:[[_boxes lastObject] objectAtIndex:i]];
            }
            [_setPasscodeTableView.tableHeaderView addSubview:boxesView];
            
            _confirmPasscodeTableView.tableHeaderView = [self headerViewForTextField:_confirmPasscodeTextField];
            [_tableViews addObject:_confirmPasscodeTableView];
            [_textFields addObject:_confirmPasscodeTextField];
            [_boxes addObject:[self boxes]];
            UIView *boxesConfirmView = [[UIView alloc] initWithFrame:CGRectMake(_mainView.bounds.size.width * 0.5 - boxesViewWidth * 0.5, MARGIN_TOP, boxesViewWidth, kPasscodeBoxHeight)];
            boxesConfirmView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
            for (int i = 0; i < [[_boxes lastObject] count]; i++) {
                [boxesConfirmView addSubview:[[_boxes lastObject] objectAtIndex:i]];
            }
            [_confirmPasscodeTableView.tableHeaderView addSubview:boxesConfirmView];
        } else {
            _enterPasscodeTableView.tableHeaderView = [self headerViewForTextField:_enterPasscodeTextField];
            [_tableViews addObject:_enterPasscodeTableView];
            [_textFields addObject:_enterPasscodeTextField];
            [_boxes addObject:[self boxes]];
            UIView *boxesView = [[UIView alloc] initWithFrame:CGRectMake(_mainView.bounds.size.width * 0.5 - boxesViewWidth * 0.5, MARGIN_TOP, boxesViewWidth, kPasscodeBoxHeight)];
            boxesView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
            for (int i = 0; i < [[_boxes lastObject] count]; i++) {
                [boxesView addSubview:[[_boxes lastObject] objectAtIndex:i]];
            }
            [_enterPasscodeTableView.tableHeaderView addSubview:boxesView];
        }
        
        [_mainView addSubview:[_tableViews objectAtIndex:0]];
        
        for (int i = 1; i < [_tableViews count]; i++) {
            UITableView *tableView = [_tableViews objectAtIndex:i];
            tableView.frame = CGRectMake(tableView.frame.origin.x + _mainView.bounds.size.width,
                                         tableView.frame.origin.y,
                                         tableView.frame.size.width,
                                         tableView.frame.size.height);
            [_mainView addSubview:tableView];
        }
        
        if (![self shouldHideControls]) {
            [[_textFields objectAtIndex:0] becomeFirstResponder];
        }
        
        [[_tableViews objectAtIndex:0] reloadData];
        [[_textFields objectAtIndex:[_tableViews count] - 1] setReturnKeyType:UIReturnKeyDone];
        
        if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
            if ([_tableViews count] > 1) {
                [self moveToNextTableView];
                [self moveToPreviousTableView];
            } else {
                UITableView *tableView = [_tableViews objectAtIndex:0];
                tableView.frame = CGRectMake(tableView.frame.origin.x,
                                             tableView.frame.origin.y,
                                             _mainView.bounds.size.width,
                                             _mainView.bounds.size.height);
            }
        }
    }

    if (_mode == KKPasscodeModeEnter) {
        if ([[KKPasscodeLock sharedLock] isLockedOut]) {
            [self setLockedOutState];
        }
        else if ([self shouldHideControls]) {
            _enterPasscodeTableView.hidden = YES;
            self.navigationController.navigationBar.hidden = YES;
        }
    }
}

- (BOOL) shouldHideControls
{
    return (!_passcodeLockOn || _isLaunchingVideoCall);
}

- (void) finishLaunchingVideoCall
{
    if (_isLaunchingVideoCall) {
        _isLaunchingVideoCall = NO;
        if (_passcodeLockOn) {
            DLog(@"Showing UI");
            _enterPasscodeTableView.hidden = NO;
            self.navigationController.navigationBar.hidden = NO;
            [_enterPasscodeTextField resignFirstResponder];
            [_enterPasscodeTextField becomeFirstResponder];
        }
    }
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void) onAppDidBecomeActive:(NSNotification*)notification
{
    _passcodeLockOn = [[KKKeychain getStringForKey:@"passcode_on"] isEqualToString:@"YES"];
    if (![[KKPasscodeLock sharedLock] isLockedOut]) {
        if (!_passcodeLockOn) {
            [self close];
        }
        else {
            [self onPasscodeUpdated:nil];
        }
    }
}

- (void) onPasscodeUpdated:(NSNotification*)notification
{
    BOOL isLockedOut = [KKPasscodeLock sharedLock].isLockedOut;
    
    if (_lockoutAlert && !isLockedOut) {
        // Close the lockout alert message if it's still up.
        [_lockoutAlert dismissWithClickedButtonIndex:0 animated:YES];
    }
    _passcodeLockOn = [[KKKeychain getStringForKey:@"passcode_on"] isEqualToString:@"YES"];
    self.navigationItem.title = _passcodeLockOn ? NSLocalizedString(@"Enter Passcode",nil) : @"";
    _enterPasscodeTableView.hidden = !_passcodeLockOn;
    self.navigationController.navigationBar.hidden = !_passcodeLockOn;
    _eraseData = [[KKPasscodeLock sharedLock] eraseOption] && [[KKKeychain getStringForKey:@"erase_data_on"] isEqualToString:@"YES"];
    _enterPasscodeTextField.delegate = self;
    _enterPasscodeTextField.text = @"";
    _failedAttemptsCount = 0;
    _failedAttemptsLabel.hidden = YES;
    _failedAttemptsView.hidden = YES;
    if (!_passcodeLockOn && !isLockedOut) {
        // Passcode was turned off. Close the passcode screen
        [_enterPasscodeTextField resignFirstResponder];
        _userCanceled = YES; // Set userCanceled so that incoming call is handled. Just is case...
        [self close];
    }
    else {
        [_enterPasscodeTextField resignFirstResponder];
        [_enterPasscodeTextField becomeFirstResponder];
    }
}


#pragma mark -
#pragma mark Private methods


- (void)cancelButtonPressed:(id)sender
{
    _userCanceled = YES;
    [self close];
}

- (void) close
{
    _isClosing = YES;
    [self dismissViewControllerAnimated:YES completion:^{
        if ([_delegate respondsToSelector:@selector(passcodeViewClosed:)]) {
            [_delegate performSelector:@selector(passcodeViewClosed:) withObject:self];
        }
    }];
}

- (void) closeAfterVideoCall
{
    [self close];
}

- (void)incrementFailedAttemptsLabel
{
  AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
  
	_enterPasscodeTextField.text = @"";
	for (int i = 0; i < kPasscodeBoxesCount; i++) {
		[[[_boxes objectAtIndex:_currentPanel] objectAtIndex:i] setImage:emptyImage];
	}		 
	
	_failedAttemptsCount += 1;
	if (_failedAttemptsCount == 1) {
		_failedAttemptsLabel.text = NSLocalizedString(@"1 Failed Passcode Attempt", @"");
	} else {
		_failedAttemptsLabel.text = [NSString stringWithFormat:NSLocalizedString(@"%i Failed Passcode Attempts", @""), _failedAttemptsCount];
	}
    
    CGSize size = [_failedAttemptsLabel.text sizeWithAttributes:@{NSFontAttributeName:[UIFont boldSystemFontOfSize:14.0]}];

	_failedAttemptsLabel.frame = _failedAttemptsView.frame = CGRectMake((_mainView.bounds.size.width - (size.width + 40.0)) / 2, 150 + MARGIN_TOP, size.width + 40.0, size.height + 10.0);
	
	CAGradientLayer *gradient = [CAGradientLayer layer];
	gradient.frame = _failedAttemptsView.bounds;				
	gradient.colors = [NSArray arrayWithObjects:
                     (id)[[UIColor colorWithRed:0.7 green:0.05 blue:0.05 alpha:1.0] CGColor], 
										 (id)[[UIColor colorWithRed:0.8 green:0.2 blue:0.2 alpha:1.0] CGColor], nil];
	[_failedAttemptsView.layer insertSublayer:gradient atIndex:0];
	_failedAttemptsView.layer.masksToBounds = YES;
	
	_failedAttemptsLabel.hidden = NO;
	_failedAttemptsView.hidden = NO;
	
	if (_failedAttemptsCount == [[KKPasscodeLock sharedLock] attemptsAllowed]) {
        
        if (_mode == KKPasscodeModeAltCode) {
            if ([_delegate respondsToSelector:@selector(didPasscodeEnteredIncorrectly:)]) {
                [_delegate didPasscodeEnteredIncorrectly:self];
            }
            [self close];
        }
        else {
            [self setLockedOutState];
        }
    }
}

- (void) setLockedOutState
{
    _enterPasscodeTextField.delegate = nil;
    [[KKPasscodeLock sharedLock] setPasscode:PASSCODE_LOCKOUT_STRING];
    
    NSString *incorrectPasscodeMessage = [[KKPasscodeLock sharedLock] failedAttemptsMessage];
    if (incorrectPasscodeMessage.length < 1) {
        incorrectPasscodeMessage = NSLocalizedString(@"You have entered an incorrect passcode too many times.", nil);
    }
    
    if (_eraseData) {
        if ([_delegate respondsToSelector:@selector(shouldEraseApplicationData:)]) {
_lockoutAlert = [[UIAlertView alloc] initWithTitle:@"" message:[NSString stringWithFormat:NSLocalizedString(@"%@ All data in this app will be deleted.", nil), incorrectPasscodeMessage] delegate:self cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles:nil];
            _lockoutAlert.tag = ConfirmTypePasscodeFailClearData;
            [_lockoutAlert show];
        }
    } else {
        if ([_delegate respondsToSelector:@selector(didPasscodeEnteredIncorrectly:)]) {
            _lockoutAlert = [[UIAlertView alloc] initWithTitle:@"" message:incorrectPasscodeMessage delegate:self cancelButtonTitle:NSLocalizedString(@"OK", nil) otherButtonTitles:nil];
            _lockoutAlert.tag = ConfirmTypePasscodeFail;
            [_lockoutAlert show];
        }
    }
}

- (void) alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    _lockoutAlert = nil;
}

- (void)moveToNextTableView
{
	_currentPanel += 1;
  
	UITableView *oldTableView = [_tableViews objectAtIndex:_currentPanel - 1];
	UITableView *newTableView = [_tableViews objectAtIndex:_currentPanel];
  
	newTableView.frame = CGRectMake(oldTableView.frame.origin.x + _mainView.bounds.size.width,
                                  oldTableView.frame.origin.y, 
                                  oldTableView.frame.size.width, 
                                  oldTableView.frame.size.height);
	
	for (int i = 0; i < kPasscodeBoxesCount; i++) {
		[[[_boxes objectAtIndex:_currentPanel] objectAtIndex:i] setImage:emptyImage];
	}
	
	[UIView beginAnimations:@"" context:nil];
	[UIView setAnimationDuration:0.25];										 
	oldTableView.frame = CGRectMake(oldTableView.frame.origin.x - _mainView.bounds.size.width, oldTableView.frame.origin.y, oldTableView.frame.size.width, oldTableView.frame.size.height);
	newTableView.frame = _mainView.frame;
	[UIView commitAnimations];
	
	
	[[_textFields objectAtIndex:_currentPanel - 1] resignFirstResponder];
	[[_textFields objectAtIndex:_currentPanel] becomeFirstResponder];

}


- (void)moveToPreviousTableView
{
	_currentPanel -= 1;
  
	UITableView *oldTableView = [_tableViews objectAtIndex:_currentPanel + 1];
	UITableView *newTableView = [_tableViews objectAtIndex:_currentPanel];
	newTableView.frame = CGRectMake(oldTableView.frame.origin.x - _mainView.bounds.size.width, oldTableView.frame.origin.y, oldTableView.frame.size.width, oldTableView.frame.size.height);
	
	for (int i = 0; i < kPasscodeBoxesCount; i++) {
		[[[_boxes objectAtIndex:_currentPanel] objectAtIndex:i] setImage:emptyImage];
	}
	
	[UIView beginAnimations:@"" context:nil];
	[UIView setAnimationDuration:0.25];										 
	oldTableView.frame = CGRectMake(oldTableView.frame.origin.x + _mainView.bounds.size.width, oldTableView.frame.origin.y, oldTableView.frame.size.width, oldTableView.frame.size.height);
	newTableView.frame = _mainView.frame;
	[UIView commitAnimations];
	
	[[_textFields objectAtIndex:_currentPanel + 1] resignFirstResponder];
	[[_textFields objectAtIndex:_currentPanel] becomeFirstResponder];
}


- (void)nextDigitPressed
{
	UITextField* textField = [_textFields objectAtIndex:_currentPanel];
	
	if (![textField.text isEqualToString:@""]) {
		
		if (_mode == KKPasscodeModeSet) {
			if ([textField isEqual:_setPasscodeTextField]) {
				[self moveToNextTableView];
			} else if ([textField isEqual:_confirmPasscodeTextField]) {
				if (![_confirmPasscodeTextField.text isEqualToString:_setPasscodeTextField.text]) {
					_confirmPasscodeTextField.text = @"";
					_setPasscodeTextField.text = @"";
					_passcodeConfirmationWarningLabel.text = NSLocalizedString(@"Passcodes did not match. Try again.", nil);
					[self moveToPreviousTableView];
				} else {
					if ([KKKeychain setString:_setPasscodeTextField.text forKey:@"passcode"]) {
						[KKKeychain setString:@"YES" forKey:@"passcode_on"];
					}
					
					if ([_delegate respondsToSelector:@selector(didSettingsChanged:)]) {
						[_delegate performSelector:@selector(didSettingsChanged:) withObject:self];
					}
					
                    [self close];
				}
			}						 
		} else if (_mode == KKPasscodeModeChange) {
			NSString* passcode = [KKKeychain getStringForKey:@"passcode"];
			if ([textField isEqual:_enterPasscodeTextField]) {
				if ([passcode isEqualToString:_enterPasscodeTextField.text]) {
					[self moveToNextTableView];
				} else {
					[self incrementFailedAttemptsLabel];
				}
			} else if ([textField isEqual:_setPasscodeTextField]) {
				if ([passcode isEqualToString:_setPasscodeTextField.text]) {
					_setPasscodeTextField.text = @"";
					_passcodeConfirmationWarningLabel.text = NSLocalizedString(@"Enter a different passcode. You cannot re-use the same passcode.", @"");
					_passcodeConfirmationWarningLabel.frame = CGRectMake(0.0, 132.0 + MARGIN_TOP, _mainView.bounds.size.width, 60.0);
				} else {
					_passcodeConfirmationWarningLabel.text = @"";
					_passcodeConfirmationWarningLabel.frame = CGRectMake(0.0, 146.0 + MARGIN_TOP, _mainView.bounds.size.width, 30.0);
					[self moveToNextTableView];
				}
			} else if ([textField isEqual:_confirmPasscodeTextField]) {
				if (![_confirmPasscodeTextField.text isEqualToString:_setPasscodeTextField.text]) {
					_confirmPasscodeTextField.text = @"";
					_setPasscodeTextField.text = @"";
					_passcodeConfirmationWarningLabel.text = NSLocalizedString(@"Passcodes did not match. Try again.", "");
					[self moveToPreviousTableView];
				} else {
					if ([KKKeychain setString:_setPasscodeTextField.text forKey:@"passcode"]) {
						[KKKeychain setString:@"YES" forKey:@"passcode_on"];
					}
					
					if ([_delegate respondsToSelector:@selector(didSettingsChanged:)]) {
						[_delegate performSelector:@selector(didSettingsChanged:) withObject:self];
					}
                    
                    [self close];
				}
			}
		}
	}		 
}

- (void)validatePasscode:(UITextField*)textField
{
    if (_mode == KKPasscodeModeDisabled) {
        NSString *passcode = [KKKeychain getStringForKey:@"passcode"];
        if ([_enterPasscodeTextField.text isEqualToString:passcode]) {
            if ([KKKeychain setString:@"NO" forKey:@"passcode_on"]) {
                [KKKeychain setString:@"" forKey:@"passcode"];
            }
            
            if ([_delegate respondsToSelector:@selector(didSettingsChanged:)]) {
                [_delegate performSelector:@selector(didSettingsChanged:) withObject:self];
            }
            
            [self close];
            
        } else {
            [self incrementFailedAttemptsLabel];
        }
    } else if (_mode == KKPasscodeModeEnter || _mode == KKPasscodeModeAltCode) {
        NSString *passcode = (_mode == KKPasscodeModeEnter) ? [KKKeychain getStringForKey:@"passcode"] : _altPasscode;
        if ([_enterPasscodeTextField.text isEqualToString:passcode]) {
            if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
                [UIView beginAnimations:@"fadeIn" context:nil];
                [UIView setAnimationDelay:0.25];
                [UIView setAnimationDuration:0.5];
                
                [UIView commitAnimations];
            }
            if ([_delegate respondsToSelector:@selector(didPasscodeEnteredCorrectly:)]) {
                [_delegate performSelector:@selector(didPasscodeEnteredCorrectly:) withObject:self];
            }
            [self close];
        } else {
            [self incrementFailedAttemptsLabel];
        }
        
    } else if (_mode == KKPasscodeModeChange) {
        NSString *passcode = [KKKeychain getStringForKey:@"passcode"];
        if ([textField isEqual:_enterPasscodeTextField]) {
            if ([passcode isEqualToString:_enterPasscodeTextField.text]) {
                [self moveToNextTableView];
            } else {
                [self incrementFailedAttemptsLabel];
            }
        } else if ([textField isEqual:_setPasscodeTextField]) {
            if ([passcode isEqualToString:_setPasscodeTextField.text]) {
                _setPasscodeTextField.text = @"";
                for (int i = 0; i < kPasscodeBoxesCount; i++) {
                    [[[_boxes objectAtIndex:_currentPanel] objectAtIndex:i] setImage:emptyImage];
                }
                _passcodeConfirmationWarningLabel.text = NSLocalizedString(@"Enter a different passcode. Cannot re-use the same passcode.", nil);
                _passcodeConfirmationWarningLabel.frame = CGRectMake(0.0, 132.0 + MARGIN_TOP, _mainView.bounds.size.width, 60.0);
            } else {
                _passcodeConfirmationWarningLabel.text = @"";
                _passcodeConfirmationWarningLabel.frame = CGRectMake(0.0, 146.0 + MARGIN_TOP, _mainView.bounds.size.width, 30.0);
                [self moveToNextTableView];
            }
        } else if ([textField isEqual:_confirmPasscodeTextField]) {
            if (![_confirmPasscodeTextField.text isEqualToString:_setPasscodeTextField.text]) {
                _confirmPasscodeTextField.text = @"";
                _setPasscodeTextField.text = @"";
                _passcodeConfirmationWarningLabel.text = NSLocalizedString(@"Passcodes did not match. Try again.", nil);
                [self moveToPreviousTableView];
            } else {
                if ([KKKeychain setString:_setPasscodeTextField.text forKey:@"passcode"]) {
                    [KKKeychain setString:@"YES" forKey:@"passcode_on"];
                }
                
                if ([_delegate respondsToSelector:@selector(didSettingsChanged:)]) {
                    [_delegate performSelector:@selector(didSettingsChanged:) withObject:self];
                }
                
                [self close];
                
            }
        }
    } else if ([textField isEqual:_setPasscodeTextField]) {
        [self moveToNextTableView];
    } else if ([textField isEqual:_confirmPasscodeTextField]) {
        if (![_confirmPasscodeTextField.text isEqualToString:_setPasscodeTextField.text]) {
            _confirmPasscodeTextField.text = @"";
            _setPasscodeTextField.text = @"";
            _passcodeConfirmationWarningLabel.text = NSLocalizedString(@"Passcodes did not match. Try again.", nil);
            [self moveToPreviousTableView];
        } else {
            if ([KKKeychain setString:_setPasscodeTextField.text forKey:@"passcode"]) {
                [KKKeychain setString:@"YES" forKey:@"passcode_on"];
            }
            
            if ([_delegate respondsToSelector:@selector(didSettingsChanged:)]) {
                [_delegate performSelector:@selector(didSettingsChanged:) withObject:self];
            }
            
            [self close];
            
        }
    }
}


- (void)doneButtonPressed
{
	UITextField *textField = [_textFields objectAtIndex:_currentPanel];
	[self validatePasscode:textField];
}


- (UIView*)headerViewForTextField:(UITextField*)textField
{
  [_mainView addSubview:textField];
	UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0.0, 0.0, _mainView.bounds.size.width, 70.0)];
	UILabel *headerLabel = [[UILabel alloc] initWithFrame:CGRectMake(0.0, 28.0 + MARGIN_TOP, _mainView.bounds.size.width, 30.0)];
	headerLabel.textColor = [UIColor colorWithRed:0.3 green:0.3 blue:0.4 alpha:1.0];
	headerLabel.backgroundColor = [UIColor clearColor];
	headerLabel.textAlignment = NSTextAlignmentCenter;
	headerLabel.font = [UIFont boldSystemFontOfSize:17.0];
	headerLabel.shadowOffset = CGSizeMake(0, 1.0);
	headerLabel.shadowColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:1.0];
	if ([textField isEqual:_setPasscodeTextField]) {
		_passcodeConfirmationWarningLabel = [[UILabel alloc] initWithFrame:CGRectMake(0.0, 146.0 + MARGIN_TOP, _mainView.bounds.size.width, 30.0)];
		_passcodeConfirmationWarningLabel.textColor = [UIColor colorWithRed:0.3 green:0.3 blue:0.4 alpha:1.0];
		_passcodeConfirmationWarningLabel.backgroundColor = [UIColor clearColor];
		_passcodeConfirmationWarningLabel.textAlignment = NSTextAlignmentCenter;
		_passcodeConfirmationWarningLabel.font = [UIFont systemFontOfSize:14.0];
		_passcodeConfirmationWarningLabel.shadowOffset = CGSizeMake(0, 1.0);
		_passcodeConfirmationWarningLabel.shadowColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:1.0];
		_passcodeConfirmationWarningLabel.text = @"";
		_passcodeConfirmationWarningLabel.numberOfLines = 0;
		_passcodeConfirmationWarningLabel.lineBreakMode = NSLineBreakByWordWrapping;
		[headerView addSubview:_passcodeConfirmationWarningLabel];
	}
	
	if ([textField isEqual:_enterPasscodeTextField]) {
		_failedAttemptsView = [[UIView alloc] init];
		_failedAttemptsLabel = [[UILabel alloc] init];
		_failedAttemptsLabel.backgroundColor = [UIColor clearColor];
		_failedAttemptsLabel.textColor = [UIColor whiteColor];
		_failedAttemptsLabel.text = @"";
		_failedAttemptsLabel.font = [UIFont boldSystemFontOfSize:14.0];
		_failedAttemptsLabel.textAlignment = NSTextAlignmentCenter;
		_failedAttemptsLabel.shadowOffset = CGSizeMake(0, -1.0);
		_failedAttemptsLabel.shadowColor = [UIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
		_failedAttemptsView.layer.cornerRadius = 14;
		_failedAttemptsView.layer.borderWidth = 1.0;
		_failedAttemptsView.layer.borderColor = [[UIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:0.25] CGColor];
		
		_failedAttemptsLabel.hidden = YES;
		_failedAttemptsView.hidden = YES;

		_failedAttemptsView.layer.masksToBounds = YES;
		
		[headerView addSubview:_failedAttemptsView];
		[headerView addSubview:_failedAttemptsLabel];
	}
	
	if (_mode == KKPasscodeModeSet) {
		if ([textField isEqual:_enterPasscodeTextField]) {
			headerLabel.text = NSLocalizedString(@"Enter your passcode", nil);
		} else if ([textField isEqual:_setPasscodeTextField]) {
			headerLabel.text = NSLocalizedString(@"Enter a passcode", nil);
		} else if ([textField isEqual:_confirmPasscodeTextField]) {
			headerLabel.text = NSLocalizedString(@"Re-enter your passcode", nil);
		}
	} else if (_mode == KKPasscodeModeDisabled) {
		headerLabel.text = NSLocalizedString(@"Enter your passcode", nil);
	} else if (_mode == KKPasscodeModeChange) {
		if ([textField isEqual:_enterPasscodeTextField]) {
			headerLabel.text = NSLocalizedString(@"Enter your old passcode", nil);
		} else if ([textField isEqual:_setPasscodeTextField]) {
			headerLabel.text = NSLocalizedString(@"Enter your new passcode", nil);
		} else {
			headerLabel.text = NSLocalizedString(@"Re-enter your new passcode", nil);
		}
    } else if (_mode == KKPasscodeModeAltCode) {
        headerLabel.text = _altPromptMessage;
	} else {
		headerLabel.text = NSLocalizedString(@"Enter your passcode", nil);
	}
  
	headerLabel.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin;
	[headerView addSubview:headerLabel];
	
	return headerView;
}


- (NSArray*)boxes
{
	NSMutableArray* squareViews = [NSMutableArray array];
	
	CGFloat squareX = (kPasscodeBoxesSpacing - kPasscodeBoxWidth) * 0.5;
	
	for (int i = 0; i < kPasscodeBoxesCount; i++) {
		UIImageView *square = [[UIImageView alloc] initWithImage:emptyImage];
		square.frame = CGRectMake(squareX, 74.0, kPasscodeBoxWidth, kPasscodeBoxHeight);
		[squareViews addObject:square];
		squareX += kPasscodeBoxesSpacing;
	}
	return [NSArray arrayWithArray:squareViews];
}

#pragma mark -
#pragma mark UITableViewDataSource methods

- (NSInteger)numberOfSectionsInTableView:(UITableView*)tableView
{
	return 0;
}


- (NSInteger)tableView:(UITableView*)tableView numberOfRowsInSection:(NSInteger)section
{
	return 1;
}


- (UITableViewCell*)tableView:(UITableView*)aTableView cellForRowAtIndexPath:(NSIndexPath*)indexPath
{
	static NSString* CellIdentifier = @"KKPasscodeViewControllerCell";
	
	UITableViewCell* cell = [aTableView dequeueReusableCellWithIdentifier:CellIdentifier];
	if (cell == nil) {
		cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
		cell.selectionStyle = UITableViewCellSelectionStyleNone;
	}
	if ([aTableView isEqual:_enterPasscodeTableView]) {
		cell.accessoryView = _enterPasscodeTextField;
	} else if ([aTableView isEqual:_setPasscodeTableView]) {
		cell.accessoryView = _setPasscodeTextField;
	} else if ([aTableView isEqual:_confirmPasscodeTableView]) {
		cell.accessoryView = _confirmPasscodeTextField;
	}
	
	return cell;
}


#pragma mark -
#pragma mark UITextFieldDelegate methods

- (BOOL)textFieldShouldReturn:(UITextField*)textField
{
	if ([textField isEqual:[_textFields lastObject]]) {
		[self doneButtonPressed];
	} else {
		[self nextDigitPressed];
	}
	return NO;
}

- (BOOL)textFieldShouldEndEditing:(UITextField *)textField
{
    return _isClosing;
}



- (BOOL)textField:(UITextField*)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString*)string
{
  NSString *result = [textField.text stringByReplacingCharactersInRange:range withString:string];
  textField.text = result;
  
  for (int i = 0; i < kPasscodeBoxesCount; i++) {
    UIImageView *square = [[_boxes objectAtIndex:_currentPanel] objectAtIndex:i];
    if (i < [result length]) {
        square.image = filledImage;
    } else {
      square.image = emptyImage;
    }
  }
  
//  if ([result length] == kPasscodeBoxesCount) {
//    [self vaildatePasscode:textField];
//  }
  
  return NO;
}




#pragma mark -
#pragma mark Memory management

#pragma mark - UIAlertViewDelegate
- (void) alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if(alertView.tag == ConfirmTypePasscodeFail){
        if ([_delegate respondsToSelector:@selector(didPasscodeEnteredIncorrectly:)]) {
            [_delegate didPasscodeEnteredIncorrectly:self];
        }
    }
    else if(alertView.tag == ConfirmTypePasscodeFailClearData){
        if ([_delegate respondsToSelector:@selector(shouldEraseApplicationData:)]) {
            [_delegate shouldEraseApplicationData:self];
        }
    }
}

@end
