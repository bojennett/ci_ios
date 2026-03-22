//
//  CIMultiTextButton.h
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIButton.h"

@interface CIMultiTextButton : CIButton

@property (nonatomic, strong) UIImage* icon;
@property (nonatomic, strong) NSString* bottomText;
@property (nonatomic, strong) NSString* topText;
@property (nonatomic, strong) NSString* topSecondText;

@end
