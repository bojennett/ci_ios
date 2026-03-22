//
//  CISubViewControllerBase.m
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CISubViewControllerBase.h"
#import "CIAppConfigurationViewController.h"

@interface CISubViewControllerBase () <CIMainHeaderViewDelegate>

@end

@implementation CISubViewControllerBase

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {

    }
    return self;
}

- (void) myInit
{
    CIMainHeaderView* headerView = [[CIMainHeaderView alloc] initWithFrame:CGRectMake(0, 0, 1024, 109)];
    headerView.delegate = self;

    if(self.view.subviews.count == 0){
        [self.view addSubview:[[UIView alloc] initWithFrame:CGRectMake(0, 20, 1024, 748)]];
    }
    
    [[self.view.subviews firstObject] addSubview:headerView];
    
    self.headerView = headerView;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self myInit];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) mainHeaderViewDidHomeButtonPressed
{
    NSLog(@"Its working good");
    //[self.navigationController popViewControllerAnimated:YES];
    
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void) mainHeaderViewDidLogoTapped
{
    NSLog(@"Its working good");
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)logNavigationEvent:(NSString*)name
{
    _headerView.logEventBaseName = name;
    [Flurry logEvent:name];
}

@end
