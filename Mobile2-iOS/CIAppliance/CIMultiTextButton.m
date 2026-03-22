//
//  CIMultiTextButton.m
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIMultiTextButton.h"
#define ICON_WIDTH 26
#define ICON_HEIGHT 26
#define ICON_TOP 15

#define BOTTOM_LABEL_MARGIN_BOTTOM 15
#define BOTTOM_LABEL_HEIGHT 20

#define TOP_LABEL_MARGIN_TOP 30
#define TOP_LABEL_HEIGHT 30

#define TOP_SECOND_LABEL_MARGIN_TOP 70

@implementation CIMultiTextButton
{
    UIImageView* _iconView;
    UILabel* _bottomLabel;
    UILabel* _topLabel;
    UILabel* _topSecondLabel;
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
    _iconView.contentMode = UIViewContentModeCenter;
    [self addSubview:_iconView];
    
    _bottomLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, frame.size.height - BOTTOM_LABEL_MARGIN_BOTTOM - BOTTOM_LABEL_HEIGHT, frame.size.width, BOTTOM_LABEL_HEIGHT)];
    [_bottomLabel setTextAlignment:NSTextAlignmentCenter];
    [_bottomLabel setFont:[UIFont systemFontOfSize:14]];
    [self addSubview:_bottomLabel];
    
    _topLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, TOP_LABEL_MARGIN_TOP, frame.size.width, TOP_LABEL_HEIGHT)];
    [_topLabel setTextAlignment:NSTextAlignmentCenter];
    [_topLabel setFont:[UIFont boldSystemFontOfSize:26]];
    [self addSubview:_topLabel];
    
    _topSecondLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, TOP_SECOND_LABEL_MARGIN_TOP, frame.size.width, TOP_LABEL_HEIGHT)];
    [_topSecondLabel setTextAlignment:NSTextAlignmentCenter];
    [_topSecondLabel setFont:[UIFont boldSystemFontOfSize:26]];
    [self addSubview:_topSecondLabel];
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

- (void) setTopText:(NSString *)topText
{
    _topLabel.text = topText;
    
    [_topLabel setTextColor:[UIColor whiteColor]];
}

- (void) setTopSecondText:(NSString *)topText
{
    _topSecondLabel.text = topText;
    
    [_topSecondLabel setTextColor:[UIColor whiteColor]];
}
@end
