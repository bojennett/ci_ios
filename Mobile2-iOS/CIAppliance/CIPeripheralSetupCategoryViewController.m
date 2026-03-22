//
//  CIPeripheralSetupCategoryViewController.m
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/17/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "CIPeripheralSetupCategoryViewController.h"
#import "CIPeripheralVendors.h"
#import "CIPeripheralVendors.h"
#import "CIActivationConfirmationViewController.h"

@interface CIPeripheralSetupCategoryViewController ()

@end

@implementation CIPeripheralSetupCategoryViewController

-(id)initWithMeasurementType:(NSString *)measurementType
{
    self.selectedMeasurementType = measurementType;
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"MeasurementTypeVendorsCell"];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    if (self.selectedMeasurementType == nil) {
        self.selectedMeasurementType = @"BP Cuff";
    }
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.title = self.selectedMeasurementType;
    [self adddonebutton];
}

-(void)adddonebutton
{
    UIBarButtonItem * doneButton = [[UIBarButtonItem alloc]
                                    initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                    target:self
                                    action:@selector(launchmainview:)];
    self.navigationItem.rightBarButtonItem = doneButton;
}

-(NSArray *)VendorsforSelectedMeasurementType:(NSString *)selectedMeasurementType
{
    if ([selectedMeasurementType isEqualToString:@"BP Cuff"]) {
        return [NSArray arrayWithObjects:@"iHealth",@"AnD", nil];
    }
    else if([selectedMeasurementType isEqualToString:@"Glucometer"]){
        return [NSArray arrayWithObjects:@"Glooko",nil];
    }
    else if([selectedMeasurementType isEqualToString:@"Spirometer"]){
        return [NSArray arrayWithObjects:@"MIR",nil];
    }
    else if([selectedMeasurementType isEqualToString:@"Weight Scale"]){
        return [NSArray arrayWithObjects:@"iHealth",@"AnD", nil];
    }
    else if([selectedMeasurementType isEqualToString:@"Pulse Oximeter"]){
        return [NSArray arrayWithObjects:@"iHealth",@"Nonin", nil];
    }

    else{
         return [NSArray arrayWithObjects:@"iHealth", nil];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [[self VendorsforSelectedMeasurementType:self.selectedMeasurementType] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *simpleTableIdentifier = @"MeasurementTypeVendorsCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:simpleTableIdentifier];
    
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:simpleTableIdentifier];
    }
    
    NSArray *vendors = [self VendorsforSelectedMeasurementType:self.selectedMeasurementType];
    cell.textLabel.text = vendors[indexPath.row];
    BOOL checkmark = [self validateSelection:vendors[indexPath.row]];
    if (checkmark) {
         cell.accessoryType = UITableViewCellAccessoryCheckmark;
    }else{
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    return cell;
}

-(BOOL)validateSelection:(NSString *)displayedVendor
{
    NSUserDefaults *DEFAULTS = [NSUserDefaults standardUserDefaults];
    if ([[DEFAULTS valueForKey:self.selectedMeasurementType] isEqualToString:displayedVendor]) {
        return true;
    }
    return false;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSUserDefaults *DEFAULTS = [NSUserDefaults standardUserDefaults];
    NSArray *vendors = [self VendorsforSelectedMeasurementType:self.selectedMeasurementType];
    NSString *vendor = vendors[indexPath.row];
    if ([DEFAULTS valueForKey:self.selectedMeasurementType] != nil) {
        [DEFAULTS removeObjectForKey:self.selectedMeasurementType];
    }
    [DEFAULTS setObject:vendor forKey:self.selectedMeasurementType];
    [DEFAULTS synchronize];
    [tableView cellForRowAtIndexPath:indexPath].accessoryType = UITableViewCellAccessoryCheckmark;
    [tableView reloadData];
    [self.vendorchangedelegate DidChangeVendor:vendors[indexPath.row]];
    
    if ([vendor isEqualToString:@"AnD"]) {
        int d = 5;
        
        UIViewController *pairingView = [[UIStoryboard storyboardWithName:@"AnDPairing" bundle:nil] instantiateViewControllerWithIdentifier:@"AnDPairingVC"];
        [self presentViewController:pairingView animated:YES completion:nil];
    }

}

-(IBAction)launchmainview:(id)sender
{
//    if ([CIAppDelegate sharedDelegate].isReconfigurationMode) {
//        [[CIAppDelegate sharedDelegate] returnToMainView];
//    }
//    else{
        [self.vendorchangedelegate onGoConfirmation];
//    }
}

-(void)refreshTitle:(nonnull NSString *)measurementType
{
    self.title = measurementType;
}

@end
