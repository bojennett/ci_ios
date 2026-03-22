//
//  CISubViewControllerBase.h
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CIButton.h"

@interface CISubViewControllerBase : UIViewController

@property (nonatomic, strong) CIMainHeaderView* headerView;

- (void)logNavigationEvent:(NSString*)name;

@end
