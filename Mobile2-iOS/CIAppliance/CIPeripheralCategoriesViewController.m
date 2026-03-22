//
//  CIPeripheralCategoriesViewController.m
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/17/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "CIPeripheralCategoriesViewController.h"
#import "NSArray+CISupportedMeasurementTypes.h"
#import "CIPeripheralVendors.h"
#import "CIPeripheralCategoryCell.h"

@interface CIPeripheralCategoriesViewController ()

@end

@implementation CIPeripheralCategoriesViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.tableView registerClass:[CIPeripheralCategoryCell class] forCellReuseIdentifier:@"MeasurementTypeCell"];
    NSIndexPath* path = [NSIndexPath indexPathForRow:0 inSection:0];
    [self.tableView selectRowAtIndexPath:path animated:YES scrollPosition:UITableViewScrollPositionNone];
    [self tableView:self.tableView didSelectRowAtIndexPath:path];
    self.tableView.delegate = self;
    self.title = @"Settings";
   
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
    NSArray *supportedMeasurements = [NSArray FetchSupportedMeasurements];
    return supportedMeasurements.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *simpleTableIdentifier = @"MeasurementTypeCell";
    NSUserDefaults *DEFAULTS = [NSUserDefaults standardUserDefaults];
    CIPeripheralCategoryCell *cell = [tableView dequeueReusableCellWithIdentifier:simpleTableIdentifier];

    if (cell == nil) {
        cell = [[CIPeripheralCategoryCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:simpleTableIdentifier];
    }
    
    NSArray *supportedMeasurements = [NSArray FetchSupportedMeasurements];
    cell.textLabel.text = supportedMeasurements[indexPath.row];
    NSString *vendorString = supportedMeasurements[indexPath.row];
    cell.vendorLabel.text = [DEFAULTS valueForKey:vendorString];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSArray *supportedMeasurements = [NSArray FetchSupportedMeasurements];
    NSString *selectedMeasurementType = supportedMeasurements[indexPath.row];
    [self.selectiondelegate didselectMeasurementType:selectedMeasurementType];
}




@end
