//
//  CITextField.h
//  CIAppliance
//
//  Created by Di Chen on 9/15/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol CITextFieldDelegate;

@interface CITextField : UITextField

@property (nonatomic, weak) id<UITextFieldDelegate, CITextFieldDelegate> delegate;

@end

@protocol CITextFieldDelegate <NSObject, UITextFieldDelegate>

@optional
- (void) textFieldDidHitBackspaceWithEmptyText:(CITextField*)textField;

@end
