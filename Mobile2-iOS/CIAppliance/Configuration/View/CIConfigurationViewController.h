//
//  CIConfigurationViewController.h
//  CIAppliance
//
//  Created by Oren Leavitt on 3/30/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CIConfigurationViewController : UIViewController

@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UISwitch* weightWireless;
@property (weak, nonatomic) IBOutlet UISwitch* weightManual;
@property (weak, nonatomic) IBOutlet UISwitch* bpWireless;
@property (weak, nonatomic) IBOutlet UISwitch* bpManual;
@property (weak, nonatomic) IBOutlet UISwitch* sugarWireless;
@property (weak, nonatomic) IBOutlet UISwitch* sugarManual;
@property (weak, nonatomic) IBOutlet UISwitch* oxWireless;
@property (weak, nonatomic) IBOutlet UISwitch* oxManual;
@property (weak, nonatomic) IBOutlet UISwitch* tempWireless;
@property (weak, nonatomic) IBOutlet UISwitch* tempManual;
@property (weak, nonatomic) IBOutlet UISwitch* peakWireless;
@property (weak, nonatomic) IBOutlet UISwitch* peakManual;

@end
