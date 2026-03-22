//
//  CIPeripheralSettingsViewController.m
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/17/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "CIPeripheralSettingsViewController.h"
#import "CIPeripheralCategoriesViewController.h"
#import "CIPeripheralSetupCategoryViewController.h"
#import "CIActivationConfirmationViewController.h"

@interface CIPeripheralSettingsViewController ()

@property(nonatomic, readonly) CIPeripheralCategoriesViewController* categoriesViewController;
@property(nonatomic, readonly) CIPeripheralSetupCategoryViewController* setupCategoryViewController;

@property(nonatomic, readonly) UINavigationController* masterViewController;
@property(nonatomic, readonly) UINavigationController* detailsViewController;


@end

@implementation CIPeripheralSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    CIPeripheralCategoriesViewController *vc1 = [self categoriesViewController];
    CIPeripheralSetupCategoryViewController *vc2 =  [self setupCategoryViewController];
    vc1.selectiondelegate = self;
    vc2.vendorchangedelegate = self;
    self.splitViewController.viewControllers = [NSArray arrayWithObjects:vc1,vc2, nil];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (CIPeripheralCategoriesViewController*) categoriesViewController
{
    return (CIPeripheralCategoriesViewController*)self.masterViewController.viewControllers[0];
}

- (CIPeripheralSetupCategoryViewController*) setupCategoryViewController
{
    return (CIPeripheralSetupCategoryViewController*)self.detailsViewController.viewControllers[0];
}

- (UINavigationController*) masterViewController
{
    return self.viewControllers.firstObject;
}

- (UINavigationController*) detailsViewController
{
    NSAssert(self.viewControllers.count == 2, @"There's no details view controller in the split view controller");
    
    return self.viewControllers[1];
}

-(void)didselectMeasurementType:(nonnull NSString *)measurementype
{
    CIPeripheralSetupCategoryViewController *vc2 =  [self setupCategoryViewController];
    vc2.selectedMeasurementType = measurementype;
    [vc2 refreshTitle:measurementype];
    [vc2.tableView reloadData];
    
}

-(void)DidChangeVendor:(NSString *)vendor
{
    CIPeripheralCategoriesViewController *vc1 = [self categoriesViewController];
    [vc1.tableView reloadData];
}

- (void) onGoConfirmation
{
    [[CIAppDelegate sharedDelegate] showMainViewWithActivation];
}



@end
