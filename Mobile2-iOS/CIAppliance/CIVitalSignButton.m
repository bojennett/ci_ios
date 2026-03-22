//
//  CIVitalSignButton.m
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIVitalSignButton.h"
#define ICON_WIDTH 26
#define ICON_HEIGHT 26
#define ICON_TOP 15

#define BOTTOM_LABEL_MARGIN_BOTTOM 15
#define BOTTOM_LABEL_HEIGHT 20
@implementation CIVitalSignButton
{
    UIImageView* _iconView;
    UILabel* _bottomLabel;
}

- (id)init
{
    self = [super init];
    if (self) {
        [self myInit2];
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    if (self) {
        [self myInit2];
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self myInit2];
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

- (void) myInit2
{
    CGRect frame = self.frame;
    
    _iconView = [[UIImageView alloc] initWithFrame:CGRectMake((frame.size.width - ICON_WIDTH)/2, ICON_TOP, ICON_WIDTH, ICON_HEIGHT)];
    
    [self addSubview:_iconView];
    
    _bottomLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, frame.size.height - BOTTOM_LABEL_MARGIN_BOTTOM - BOTTOM_LABEL_HEIGHT, frame.size.width, BOTTOM_LABEL_HEIGHT)];
    [_bottomLabel setTextAlignment:NSTextAlignmentCenter];
    [_bottomLabel setFont:[UIFont systemFontOfSize:14]];
    [self addSubview:_bottomLabel];
}

- (void) setIcon:(UIImage *)icon
{
    _iconView.image = icon;
}

- (void) setBottomText:(NSString *)bottomText
{
    _bottomLabel.text = bottomText;
    
    [_bottomLabel setTextColor:[UIColor whiteColor]];
}
@end
