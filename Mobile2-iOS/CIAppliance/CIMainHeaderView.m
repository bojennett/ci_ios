//
//  CIMainHeaderView.m
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIMainHeaderView.h"
#import <AudioToolbox/AudioToolbox.h>


@implementation CIMainHeaderView
{
    UILabel* _titleLabel;
    UILabel* _greetingLabel;
    UIView* _homeIconView;
    UIImageView* _onlineStatus;
    UILabel* homeLabel;
    BOOL values;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    self = [super initWithCoder:coder];
    if (self) {
        [self myInit];
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self myInit];
    }
    return self;
}

- (void) dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void) setTitle:(NSString *)title
{
    _greetingLabel.text = nil;
    _titleLabel.text = title;
}

- (void) setGreeting:(NSString *)greeting
{
    _titleLabel.text = nil;
    _greetingLabel.text = greeting;
}

- (void) setShowHomeIcon:(BOOL)showHomeIcon
{
    _homeIconView.hidden = !showHomeIcon;
}

- (void) setIsConnected:(BOOL)status
{
    if (status) {
        [_onlineStatus setImage:[UIImage imageNamed:@"Connected.png"]];
    } else {
        [_onlineStatus setImage:[UIImage imageNamed:@"Disconnected.png"]];
    }
}

- (void) myInit
{
    UIImageView* bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 1024, 109)];
    UIImage* bg = [[UIImage imageNamed:@"TitleBg.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(55, 1, 55, 1) resizingMode:UIImageResizingModeStretch];
    [bgImageView setImage:bg];
    [self addSubview:bgImageView];
    
    _titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(237, 27, 540, 50)];
    [_titleLabel setFont:[UIFont systemFontOfSize:40]];
    [_titleLabel setTextColor:[UIColor colorWithRed:0.33 green:0.33 blue:0.33 alpha:1]];
    [_titleLabel setTextAlignment:NSTextAlignmentCenter];
    [_titleLabel setAdjustsFontSizeToFitWidth:YES];
    [_titleLabel setNumberOfLines:0];
    [_titleLabel setMinimumScaleFactor:0.4];
    [self addSubview:_titleLabel];
    
    _greetingLabel = [[UILabel alloc] initWithFrame:CGRectMake(48, 27, 670, 50)];
    [_greetingLabel setFont:[UIFont systemFontOfSize:45]];
    [_greetingLabel setTextColor:[UIColor colorWithRed:0.33 green:0.33 blue:0.33 alpha:1]];
    [_greetingLabel setAdjustsFontSizeToFitWidth:YES];
    [self addSubview:_greetingLabel];
    

    UIImageView* imageView = [[UIImageView alloc] initWithFrame:CGRectMake(775, 32, 177, 45)];
    imageView.image = [UIImage imageNamed:@"LogoSmall.png"];
    [imageView setUserInteractionEnabled:YES];
    UITapGestureRecognizer* tripleTapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTripleTap:)];
    tripleTapGestureRecognizer.numberOfTapsRequired = 3;
    [imageView addGestureRecognizer:tripleTapGestureRecognizer];
    [self addSubview:imageView];
    
    _onlineStatus = [[UIImageView alloc] initWithFrame:CGRectMake(965, 36, 40, 33)];
    [self addSubview:_onlineStatus];
    
    _homeIconView = [[UIView alloc] initWithFrame:CGRectMake(48, 26, 46, 58)];
    [_homeIconView setUserInteractionEnabled:YES];
    UITapGestureRecognizer* tapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onHomeTapped:)];
    [_homeIconView addGestureRecognizer:tapGestureRecognizer];
    
    [self addSubview:_homeIconView];
    
    UIImageView* homeIcon = [[UIImageView alloc] initWithFrame:CGRectMake(2, 0, 42, 41)];
    homeIcon.image = [UIImage imageNamed:@"HomeIcon.png"];
    homeIcon.userInteractionEnabled = YES;
    [_homeIconView addSubview:homeIcon];
    
    //Localization Changes ---- Om Bhagwan
    NSString * language = [[NSLocale preferredLanguages] objectAtIndex:0];
    if ([language  isEqualToString:@"fr-US"]) {
        homeLabel = [[UILabel alloc] initWithFrame:CGRectMake(-5, 41, 60, 16)];//@"en-US"
    }
    else if ([language  isEqualToString:@"en-US"])
    {
       homeLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 41, 46, 16)];
    }
    else
    {
        homeLabel = [[UILabel alloc] initWithFrame:CGRectMake(-30, 41, 120, 16)];
    }
    

    
    [homeLabel setText:NSLocalizedString(@"HOME", nil)];
    [homeLabel setTextColor:[UIColor colorWithRed:50.0/255 green:115.0/255 blue:169.0/255 alpha:1]];
    [homeLabel setFont:[UIFont systemFontOfSize:15]];
    [homeLabel setTextAlignment:NSTextAlignmentCenter];
    [_homeIconView addSubview:homeLabel];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onConnectionStateChanged:) name:NOTIFICATION_CONNECTION_STATE_CHANGED object:nil];
    [self onConnectionStateChanged:nil];
}

- (IBAction)onHomeTapped:(id)sender {
  
    AudioServicesPlaySystemSound(0x450);
    if (_logEventBaseName.length > 0) {
        NSString* logLeavingViewName = [NSString stringWithFormat:NSLocalizedString(@"Leaving_%@", nil), _logEventBaseName];
        [Flurry logEvent:logLeavingViewName];
        DLog(@"Returning home from: %@", logLeavingViewName);
    }
    //[self.delegate mainHeaderViewDidHomeButtonPressed];
    [self.delegate mainHeaderViewDidHomeButtonPressed];
}

- (void) onConnectionStateChanged:(NSNotification*)notification
{
    if ([CIAppDelegate sharedDelegate].isConnectionAvailable) {
        [_onlineStatus setImage:[UIImage imageNamed:@"Connected.png"]];
    } else {
        [_onlineStatus setImage:[UIImage imageNamed:@"Disconnected.png"]];
    }
}

- (void) onTripleTap:(id)sender
{
//    CIAppDelegate* appDelegate = [CIAppDelegate sharedDelegate];
//    
//    /*
//     First, ask user for pin code
//     */
//    [appDelegate promptForConfigrationPasscodeWithCompletion:
//     
//     ^(BOOL success)
//     {
//         /*
//          If pin code was keyed in correctly, exit the Single App mode
//          */
//         if(success)
//         {
//             // Turn off Single App Mode
//             [appDelegate activateSingleAppMode:NO completion:
//              ^()
//              {
//                  [appDelegate showGeneralAlert:nil withTitle:@"Exited single access mode"];
//              }];
//         }
//     }];

    
    [_delegate mainHeaderViewDidLogoTapped];
}

@end
