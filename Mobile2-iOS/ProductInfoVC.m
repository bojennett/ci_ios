//
//  ProductInfoVC.m
//  CIAppliance
//
//  Created by Nugeni on 19/01/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "ProductInfoVC.h"
#import "CIMainHeaderView.h"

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
    if([preferredLanguage isEqualToString:@"en-US"])
    {
        self.headerView.title = @"Product Information";
    }
    else if ([preferredLanguage isEqualToString:@"fr-US"])
    {
        self.headerView.title = @"Information produit";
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
    
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}
-(void)ButtonLangaugeSetting
{
    
    NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
    
    if([preferredLanguage isEqualToString:@"en-US"])
    {
         [_backBtn setTitle:@"Back" forState:UIControlStateNormal];
    }
    else if ([preferredLanguage isEqualToString:@"fr-US"])
    {
        [_backBtn setTitle:@"Arrière" forState:UIControlStateNormal];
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
