//
//  CIActivationBirthDateViewController.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CIActivationBirthDateViewController : UIViewController

@property (nonatomic, weak) IBOutlet CIActivationBirthDateView* actionBirthDateView;

@property (weak, nonatomic) IBOutlet CIButton* nextButton;

- (IBAction) onActivateButtonPressed:(id)sender;
@end
