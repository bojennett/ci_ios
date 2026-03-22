//
//  CIPeripheralSetupCategoryViewController.h
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/17/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@class CIPeripheralSetupCategoryViewController;

@protocol CIPeripheralVendorChange

-(void)DidChangeVendor:(nonnull NSString *)vendor;
-(void)onGoConfirmation;

@end

@interface CIPeripheralSetupCategoryViewController : UITableViewController

@property (nonnull,nonatomic,strong) NSString *selectedMeasurementType;
@property (nullable,nonatomic,weak) id<CIPeripheralVendorChange> vendorchangedelegate;


-(nonnull id)initWithMeasurementType:(nonnull NSString *)measurementType;
-(void)refreshTitle:(nonnull NSString *)measurementType;



@end
