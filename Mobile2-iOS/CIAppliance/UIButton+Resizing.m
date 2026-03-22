//
//  UIButton+Resizing.m
//  CIAppliance
//
//  Created by Di Chen on 9/24/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "UIButton+Resizing.h"

@implementation UIButton (Resizing)

- (void)setFrame:(CGRect)frame
{
    CGRect rect = CGRectMake(0, 0, frame.size.width, frame.size.height);
    for (UIView* view in self.subviews) {
        [view setFrame:rect];
    }
    
    [super setFrame:frame];
    
//    for (CALayer* l in self.layer.sublayers) {
//        l.frame = rect;
//    }
    
//    self.layer.frame = frame;
    
}
@end
