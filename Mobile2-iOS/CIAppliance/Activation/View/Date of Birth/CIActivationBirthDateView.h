//
//  CIActivationBirthDateView.h
//  CIAppliance
//
//  Created by Di Chen on 9/16/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CIActivationInputViewBase.h"

@protocol CIActivationBirthDateViewDelegate;

@interface CIActivationBirthDateView : CIActivationInputViewBase

@property (nonatomic, strong) NSDate* birthDate;
@property (nonatomic, weak) id<CIActivationBirthDateViewDelegate> delegate;

- (void) goNext;
@end

@protocol CIActivationBirthDateViewDelegate <NSObject>

- (void) activationBirthDateView:(CIActivationBirthDateView*)view didCompleteWithBirthDate:(NSDate*)birthDate;

@end

