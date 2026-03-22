//
//  CIActivationErrorViewController.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    CIActivationErrorInvalidCode,
    CIActivationErrorInvalidCredential,
}CIActivationError;

@protocol CIActivationErrorViewControllerDelegate;

@interface CIActivationErrorViewController : UIViewController

@property (assign, nonatomic) CIActivationError type;
@property (weak, nonatomic) IBOutlet UILabel *messageText;
@property (weak, nonatomic) IBOutlet UILabel *suggestion1Text;
@property (weak, nonatomic) IBOutlet UILabel *suggestion2Text;
@property (weak, nonatomic) IBOutlet CIButton* retryButton;

- (id) initWithErrorInfo:(NSDictionary*)errorInfo error:(NSError*)error type:(CIActivationError)type;

@property (nonatomic, weak) id<CIActivationErrorViewControllerDelegate> delegate;

- (IBAction) onRetry:(id)sender;
@end

@protocol CIActivationErrorViewControllerDelegate <NSObject>

- (void) activationErrorViewControllerDidRetryClicked:(CIActivationErrorViewController*) controller;

@end
