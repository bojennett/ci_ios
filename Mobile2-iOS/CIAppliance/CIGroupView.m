//
//  CIGroupView.m
//  CIAppliance
//
//  Created by Di Chen on 9/9/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIGroupView.h"

@implementation CIGroupView
{
    CAGradientLayer* _gradientLayer;
}

static NSArray* colors;

+(void)initialize
{
    
    colors = [NSArray arrayWithObjects:
              (id)[[UIColor colorWithRed:0.81 green:0.81 blue:0.81 alpha:1] CGColor],
              (id)[[UIColor whiteColor] CGColor],
              (id)[[UIColor whiteColor] CGColor],
              (id)[[UIColor colorWithRed:0.96 green:0.96 blue:0.96 alpha:1] CGColor], nil];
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
    
    self.layer.cornerRadius = 5.0f;
    self.layer.masksToBounds = YES;
    self.layer.borderColor = [[UIColor colorWithRed:0.616 green:0.616 blue:0.616 alpha:1] CGColor];
    self.layer.borderWidth = 1;
    
    _gradientLayer = [[CAGradientLayer alloc] init];
    _gradientLayer.frame = self.layer.bounds;
    
    NSArray* locations = [NSArray arrayWithObjects:@0, @0.30, @0.95, @1, nil];
    
    [_gradientLayer setLocations:locations];
    
    [self.layer insertSublayer:_gradientLayer atIndex:0];
    
    [_gradientLayer setColors:colors];
}

@end
