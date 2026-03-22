//
//  ProductInfoVC.m
//  CIAppliance
//
//  Created by Nugeni on 19/01/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "ProductInfoVC.h"
#import "CIMainHeaderView.h"
#import "CIAppConfigurationViewController.h"

@interface ProductInfoVC ()<CIMainHeaderViewDelegate>

@property (weak, nonatomic) IBOutlet CIMainHeaderView *headerView;
@property (weak, nonatomic) IBOutlet CIButton *backBtn;

@property (weak, nonatomic) IBOutlet UILabel *infoLbl;

@property (weak, nonatomic) IBOutlet UILabel *InfoLablForSpanishLng;

@property (weak, nonatomic) IBOutlet UILabel *frechLangaugeLbl;


@end

@implementation ProductInfoVC

- (void)viewDidLoad {
    [super viewDidLoad];
    
      self.headerView.delegate = self;
      self.headerView.showHomeIcon = NO;
    NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
     //Check For English Lagauage or Frech Langauge ---- Om Bhagwan
    if([preferredLanguage isEqualToString:@"en-US"] || [preferredLanguage isEqualToString:@"en-ES"]||[preferredLanguage isEqualToString:@"en-GB"])
    {
        self.headerView.title = @"Product Information";
    }
    else
    {
        self.headerView.title = @"Información del Producto";
    }

      self.backBtn.buttonStyle = CIButtonStyleOrange;
    
    [self.backBtn addTarget:self
                 action:@selector(ActionForBackDashBoardScreen)
       forControlEvents:UIControlEventTouchUpInside];

    [self ButtonLangaugeSetting];
    [self setMainAddress];
    
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

#pragma mark - CIMainHeaderViewDelegate

- (void) mainHeaderViewDidLogoTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}


-(void)setMainAddress
{
       self.version.text = [NSString stringWithFormat:@"%@",[CIUniversal appVersion]];
}

-(void)ButtonLangaugeSetting
{
    
    NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
    
    if([preferredLanguage isEqualToString:@"en-US"] || [preferredLanguage isEqualToString:@"en-ES"]||[preferredLanguage isEqualToString:@"en-GB"])
    {
         [_backBtn setTitle:@"Back" forState:UIControlStateNormal];
    }

    else
    {
        [_backBtn setTitle:@"Espalda" forState:UIControlStateNormal];
    }
    
}

-(void)ActionForBackDashBoardScreen
{
    [self.navigationController popViewControllerAnimated:YES];
    NSLog(@"This is working");

}

- (IBAction)hyperLinkbutton:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://www.careinnovations.com"]];
}
@end
