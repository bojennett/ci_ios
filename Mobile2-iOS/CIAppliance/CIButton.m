//
//  CIButton.m
//  CIAppliance
//
//  Created by Di Chen on 9/9/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIButton.h"
#import <AudioToolbox/AudioToolbox.h>


@interface CIButton()
@end


@implementation CIButton
{
    CAGradientLayer* _gradientLayer;
}

static NSArray* blueColors;
static NSArray* orangeColors;
static NSArray* greenColors;
static NSArray* grayColors;
static NSArray* lightGrayColors;
static UIColor* blueBorder;
static UIColor* orangeBorder;
static UIColor* greenBorder;
static UIColor* grayBorder;
static UIColor* lightGrayBorder;

+ (void)initialize
{
    blueColors = [NSArray arrayWithObjects:
                  (id)[[UIColor colorWithRed:69.0/255.0 green:157.0/255 blue:229.0/255 alpha:1] CGColor],
                  (id)[[UIColor colorWithRed:69.0/255.0 green:157.0/255 blue:229.0/255 alpha:1] CGColor],
                  (id)[[UIColor colorWithRed:49.0/255 green:128.0/255 blue:205.0/255 alpha:1] CGColor],
                  (id)[[UIColor colorWithRed:49.0/255 green:128.0/255 blue:205.0/255 alpha:1] CGColor], nil];;
    orangeColors = [NSArray arrayWithObjects:
                    (id)[[UIColor colorWithRed:1 green:113.0/255 blue:0.0 alpha:1] CGColor],
                    (id)[[UIColor colorWithRed:1 green:113.0/255 blue:0.0 alpha:1] CGColor],
                    (id)[[UIColor colorWithRed:249.0/255 green:90.0/255 blue:0.0 alpha:1] CGColor],
                    (id)[[UIColor colorWithRed:249.0/255 green:90.0/255 blue:0.0 alpha:1] CGColor], nil];
    
    greenColors = [NSArray arrayWithObjects:
                   (id)[[UIColor colorWithRed:81.0/255 green:136.0/255 blue:71.0/255 alpha:1] CGColor],
                   (id)[[UIColor colorWithRed:81.0/255 green:136.0/255 blue:71.0/255 alpha:1] CGColor],
                   (id)[[UIColor colorWithRed:57.0/255 green:104.0/255 blue:50.0/255 alpha:1] CGColor],
                   (id)[[UIColor colorWithRed:57.0/255 green:104.0/255 blue:50.0/255 alpha:1] CGColor], nil];
    
    grayColors = [NSArray arrayWithObjects:
                   (id)[[UIColor colorWithRed:0.74 green:0.74 blue:0.74 alpha:1] CGColor],
                   (id)[[UIColor colorWithRed:0.74 green:0.74 blue:0.74 alpha:1] CGColor],
                   (id)[[UIColor colorWithRed:0.6 green:0.6 blue:0.6 alpha:1] CGColor],
                   (id)[[UIColor colorWithRed:0.6 green:0.6 blue:0.6 alpha:1] CGColor], nil];
    
    lightGrayColors = [NSArray arrayWithObjects:
                  (id)[[UIColor colorWithRed:0.97 green:0.97 blue:0.97 alpha:1] CGColor],
                  (id)[[UIColor colorWithRed:0.97 green:0.97 blue:0.97 alpha:1] CGColor],
                  (id)[[UIColor colorWithRed:0.97 green:0.97 blue:0.97 alpha:1] CGColor],
                  (id)[[UIColor colorWithRed:0.97 green:0.97 blue:0.97 alpha:1] CGColor], nil];
    
    blueBorder = [UIColor colorWithRed:14.0/255 green:98.0/255 blue:168.0/255 alpha:1];
    orangeBorder = [UIColor colorWithRed:197.0/255 green:68.0/255 blue:0.0 alpha:1];
    greenBorder = [UIColor colorWithRed:58.0/255 green:106.0/255 blue:59.0/255 alpha:1];
    grayBorder = [UIColor colorWithRed:0.4 green:0.4 blue:0.4 alpha:1];
    lightGrayBorder = [UIColor colorWithRed:50.0/255 green:115.0/255 blue:169.0/255 alpha:1];
}

- (id)init
{
    self = [super init];
    if (self) {
        [self myInit];
    }
    return self;
}

 - (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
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

- (void) setButtonStyle:(CIButtonStyle)buttonStyle
{
    _buttonStyle = buttonStyle;
    
    [self setColors];
}

- (void) setEnabled:(BOOL)enabled
{
    [super setEnabled:enabled];

    [self setColors];
}

- (void) setSelected:(BOOL)selected
{
    [super setSelected:selected];
    
    [self setColors];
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
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
    
    self.contentEdgeInsets = UIEdgeInsetsMake(0, 15, 0, 15);
    
    self.layer.cornerRadius = 10.0f;
    self.layer.masksToBounds = YES;
    self.layer.borderWidth = 1;
    
    _gradientLayer = [[CAGradientLayer alloc] init];
    _gradientLayer.frame = self.layer.bounds;
    
    NSArray* locations = [NSArray arrayWithObjects:@0, @0.40, @0.60, @1, nil];
    
    [_gradientLayer setLocations:locations];
    
    [self.layer insertSublayer:_gradientLayer atIndex:0];
    
    [self bringSubviewToFront:self.imageView];
    
    [self setColors];
    
    [self addTarget:self action:@selector(onMyCIButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
}

- (void) setColors
{
    NSArray* colors = [self getGradientColors];
    
    [_gradientLayer setColors:colors];
    
    self.layer.borderColor = [[self getBorderColor] CGColor];
}

- (UIColor*) getBorderColor
{
    if(!self.isEnabled)
        return grayBorder;
    
    if(self.selected)
        return blueBorder;

    switch (_buttonStyle) {
        case CIButtonStyleBlue:
            return blueBorder;
        case CIButtonStyleOrange:
            return orangeBorder;
        case CIButtonStyleGreen:
            return greenBorder;
        case CIButtonStyleGray:
            return grayBorder;
        case CIButtonStyleLightGray:
            return lightGrayBorder;
        default:
            return blueBorder;
    }
}

- (NSArray*) getGradientColors
{
    if(!self.isEnabled)
        return grayColors;
    
    if(self.selected)
        return blueColors;
    
    switch (_buttonStyle) {
        case CIButtonStyleBlue:
            return blueColors;
        case CIButtonStyleOrange:
            return orangeColors;
        case CIButtonStyleGreen:
            return greenColors;
        case CIButtonStyleGray:
            return grayColors;
        case CIButtonStyleLightGray:
            return lightGrayColors;
        default:
            return blueColors;
    }
}

- (void) onMyCIButtonClicked:(id)sender
{
    AudioServicesPlaySystemSound(0x450);
}


+ (CIButton*)makeButton:(CGRect)frame title:(NSString*)title fontSize:(CGFloat)fontSize target:(NSObject*)target action:(SEL)action
{
    CIButton* button = [[CIButton alloc] initWithFrame:frame];
    [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    button.buttonStyle = CIButtonStyleBlue;
    [button setTitle:title forState:UIControlStateNormal];
    [button.titleLabel setFont:[UIFont boldSystemFontOfSize:fontSize]];
    [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    
    return button;
}

+ (CIButton*)makeNextStepButton:(CGRect)frame target:(NSObject*)target action:(SEL)action
{
    return [self makeStandardBlueButton:frame title:HS_BUTTON_TEXT_NEXT_STEP target:target action:action];
}

+ (CIButton*)makeStandardBlueButton:(CGRect)frame title:(NSString*)title target:(NSObject*)target action:(SEL)action
{
    CIButton* button = [[CIButton alloc] initWithFrame:frame];
    [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    button.buttonStyle = CIButtonStyleBlue;
    [button setTitle:title forState:UIControlStateNormal];
    [button.titleLabel setFont:[UIFont boldSystemFontOfSize:30]];
    [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    
    return button;
}

@end
