//
//  CIPeripheralSettingsViewController.h
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/17/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CIPeripheralCategoriesViewController.h"
#import "CIPeripheralSetupCategoryViewController.h"

@interface CIPeripheralSettingsViewController : UISplitViewController<CIPeripheralCategorySelection,CIPeripheralVendorChange>

@end
