//
//  CIVitalSignViewController.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CISubViewControllerBase.h"


@class CIHealthSessionElement;


@interface CIVitalSignViewController : CISubViewControllerBase

@property (nonatomic, assign) CIMeasurementType measurementType;

@property (nonatomic, strong) IBOutlet UILabel* staticTextLabel;
@property (nonatomic, strong) IBOutlet UILabel* readingUnitLabel;
@property (nonatomic, strong) IBOutlet UILabel* readingValueLabel;
@property (nonatomic, strong) IBOutlet UILabel* readingTimeLabel;

@end
