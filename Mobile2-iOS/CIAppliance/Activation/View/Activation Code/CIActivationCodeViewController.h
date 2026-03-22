//
//  CIActivationCodeViewController.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CIAppliance-Swift.h"


@interface CIActivationCodeViewController : UIViewController

@property (weak, nonatomic) IBOutlet ActivationCodeView* activationCodeView;
@property (weak, nonatomic) IBOutlet CIButton* nextButton;

- (IBAction) onNextButtonPressed:(id)sender;

@end
