//
//  CIWelcomeHeaderView.m
//  CIAppliance
//
//  Created by Di Chen on 9/15/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIWelcomeHeaderView.h"

@implementation CIWelcomeHeaderView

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

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

- (void) myInit
{
    UIImageView* bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 1024, 109)];
    UIImage* bg = [[UIImage imageNamed:@"TitleBg.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(55, 1, 55, 1) resizingMode:UIImageResizingModeStretch];
    [bgImageView setImage:bg];
    [self addSubview:bgImageView];
    
    
    UILabel* label = [[UILabel alloc] initWithFrame:CGRectMake(245, 27, 255, 50)];
    [label setFont:[UIFont systemFontOfSize:45]];
    [label setText:NSLocalizedString(@"Welcome to", nil)];
    [self addSubview:label];
    
    UIImageView* imageView = [[UIImageView alloc] initWithFrame:CGRectMake(493, 18, 287, 75)];
    imageView.image = [UIImage imageNamed:@"LogoLarge.png"];
    [self addSubview:imageView];
}

@end
