//
//  CIVitalSignHistoryViewController.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CorePlot-CocoaTouch.h"

@interface CIVitalSignHistoryViewController : CISubViewControllerBase

@property (nonatomic, assign) CIMeasurementType measurementType;

@property (nonatomic, weak) IBOutlet UIButton* displayingToggleButton;

@property (nonatomic, weak) IBOutlet UIView* tableViewContainer;
@property (nonatomic, weak) IBOutlet CPTGraphHostingView* chartViewContainer;
@property (nonatomic, weak) IBOutlet UITableView* tableView;

@end
