//
//  CIActivationInputViewBase.m
//  CIAppliance
//
//  Created by Oren Leavitt on 12/12/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIActivationInputViewBase.h"


@implementation CIActivationInputViewBase

- (void) commonInit
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onKeyboardDidHide:) name:UIKeyboardDidHideNotification object:nil];
    [self checkCompleteness];
}

- (void) dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void) onKeyboardDidHide:(NSNotification*)notification
{
    [self focus];
}

- (void) focus
{
    [self setFocusAtIndex:(_currentTextField ? [_items indexOfObject:_currentTextField] : 0)];
}

- (void) setFocusAtIndex:(NSInteger)index
{
    _currentTextField = [_items objectAtIndex:index];
    [_currentTextField becomeFirstResponder];
}

- (void) checkCompleteness
{
    BOOL isComplete = YES;
    for (UITextField* textField in _items) {
        if (textField.text.length != 1) {
            isComplete = NO;
            break;
        }
    }
    
    _isComplete = isComplete;
}

- (void) checkNextStep
{
    NSInteger index = [_items indexOfObject:_currentTextField];
    
    if(index == _items.count - 1){
        _currentTextField.returnKeyType = (_currentTextField.text.length > 0) ? UIReturnKeyGo : UIReturnKeyNext;
        
        // NOTE: reloadInputViews is not working on iOS 8!
        // [_currentTextField reloadInputViews];
        [_currentTextField resignFirstResponder];
        [_currentTextField becomeFirstResponder];
    }
}

- (void) shouldGoNext
{
    NSInteger index = [_items indexOfObject:_currentTextField];
    
    if(index < _items.count - 1){
        
        [self setFocusAtIndex:index + 1];
    }
}

- (void) goPreviousAndBackspace
{
    NSInteger index = [_items indexOfObject:_currentTextField];
    
    if(index > 0){
        [self setFocusAtIndex:index - 1];
        
        if(_currentTextField.text.length > 0){
            _loading = YES;
            [_currentTextField deleteBackward];
            _loading = NO;
        }
    }
}

@end
