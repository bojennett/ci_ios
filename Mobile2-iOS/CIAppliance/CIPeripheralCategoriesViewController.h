//
//  CIPeripheralCategoriesViewController.h
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/17/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@class CIPeripheralCategoriesViewController;

@protocol CIPeripheralCategorySelection

-(void)didselectMeasurementType:(nonnull NSString *)measurementype;

@end

@interface CIPeripheralCategoriesViewController : UITableViewController

@property (nullable,nonatomic,weak) id<CIPeripheralCategorySelection> selectiondelegate;

@end
