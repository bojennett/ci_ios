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

#import <UIKit/UIKit.h>


#define kPasscodeBoxesCount        8
#define kPasscodeBoxesSpacing      30.0

#define kPasscodeBoxWidth        20.0
#define kPasscodeBoxHeight       20.0


// The mode which controls the passcode view behavior
enum {
  /**
   * Displays the passcode enter view, which the user has to enter the correct passcode
   */
	KKPasscodeModeEnter = 0,
  
  /**
   * Creates a new passcode. This allows the user to enter a new passcode then
   * imediately verify it.
   */
	KKPasscodeModeSet = 1,
  
  /**
   * Disables an existing passcode. This allows the user to disable the passcode lock by 
   * entering the passcode
   */
	KKPasscodeModeDisabled = 2,
  
  /**
   * Changes an existing passcode. This allows the user to change the passcode by 
   * entering the existing passcode, followed by a new passcode
   */
	KKPasscodeModeChange = 3,
    
    /**
     * Use an alternate code supplied by the client app via the "altPasscode" property
     * instead of the code/settings stored in the keychain.
     */
    KKPasscodeModeAltCode = 4
};
typedef NSUInteger KKPasscodeMode;


@class KKPasscodeViewController;

@protocol KKPasscodeViewControllerDelegate <NSObject>

- (void)didPasscodeEnteredIncorrectly:(KKPasscodeViewController*)viewController;

@optional
- (void)shouldEraseApplicationData:(KKPasscodeViewController*)viewController;
- (void)didPasscodeEnteredCorrectly:(KKPasscodeViewController*)viewController;
- (void)didSettingsChanged:(KKPasscodeViewController*)viewController;
- (void) passcodeViewClosed:(KKPasscodeViewController*)viewController;

@end


@interface KKPasscodeViewController : UIViewController <UITextFieldDelegate, UITableViewDelegate, UITableViewDataSource> {
	
  // delegate which called when major events happens
	id<KKPasscodeViewControllerDelegate> __unsafe_unretained _delegate;
	
	UILabel* _passcodeConfirmationWarningLabel;
	UIView* _failedAttemptsView;
	UILabel* _failedAttemptsLabel;
  
  // failed attempts counter
	NSInteger _failedAttemptsCount;
	
  // the current panel that being displayed
	NSUInteger _currentPanel;
  
  // used to transition between table views
	NSMutableArray* _tableViews;
  
  // array of passcode entry text fields
	NSMutableArray* _textFields;
  
	NSMutableArray* _boxes;
	
	UITableView* _enterPasscodeTableView;
	UITextField* _enterPasscodeTextField;
	
	UITableView* _setPasscodeTableView;
	UITextField* _setPasscodeTextField;
	
	UITableView* _confirmPasscodeTableView;
	UITextField* _confirmPasscodeTextField;
	
  // readwrite override for passlock mode
	KKPasscodeMode _mode;
	
  // whatever the passcode lock is turned on or off
	BOOL _passcodeLockOn;

  // whatever the erase data option is turned on or off
  BOOL _eraseData;
}

@property (nonatomic, unsafe_unretained) id <KKPasscodeViewControllerDelegate> delegate; 
@property (nonatomic, assign) KKPasscodeMode mode;
@property (nonatomic, assign) BOOL hideCancel;
@property (nonatomic, assign) BOOL userCanceled;
@property (nonatomic, assign) BOOL isLaunchingVideoCall;

// Alternate passcode for use with the "KKPasscodeModeAltCode" mode
@property (nonatomic, retain) NSString * altPasscode;

// Alternate prompt message for use with the "KKPasscodeModeAltCode" mode
@property (nonatomic, retain) NSString * altPromptMessage;

- (void) finishLaunchingVideoCall;
- (void) closeAfterVideoCall;

@end

