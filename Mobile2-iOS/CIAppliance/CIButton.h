//
//  CIButton.h
//  CIAppliance
//
//  Created by Di Chen on 9/9/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum{
    CIButtonStyleBlue,
    CIButtonStyleOrange,
    CIButtonStyleGreen,
    CIButtonStyleGray,
    CIButtonStyleLightGray,
}CIButtonStyle;

@interface CIButton : UIButton

@property (nonatomic, assign) CIButtonStyle buttonStyle;

+ (CIButton*)makeButton:(CGRect)frame title:(NSString*)title fontSize:(CGFloat)fontSize target:(NSObject*)target action:(SEL)action;
+ (CIButton*)makeNextStepButton:(CGRect)frame target:(NSObject*)target action:(SEL)action;
+ (CIButton*)makeStandardBlueButton:(CGRect)frame title:(NSString*)title target:(NSObject*)target action:(SEL)action;

@end
