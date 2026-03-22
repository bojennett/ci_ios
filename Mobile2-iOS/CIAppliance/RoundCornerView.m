//
//  RoundCornerView.m
//  CIAppliance
//
//  Created by Di Chen on 9/9/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "RoundCornerView.h"

@implementation RoundCornerView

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
    self.layer.borderColor = [[UIColor blackColor] CGColor];
    self.layer.borderWidth = 1;
}

@end
