//
//  CIActivationInputViewBase.h
//  CIAppliance
//
//  Created by Oren Leavitt on 12/12/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CIActivationInputViewBase : UIView
{
    BOOL _loading;
    BOOL _isComplete;
    NSMutableArray* _groups;
    NSMutableArray* _items;
    UITextField* _currentTextField;
}

- (void) commonInit;
- (void) focus;
- (void) setFocusAtIndex:(NSInteger)index;
- (void) checkCompleteness;
- (void) checkNextStep;
- (void) shouldGoNext;
- (void) goPreviousAndBackspace;

@end
