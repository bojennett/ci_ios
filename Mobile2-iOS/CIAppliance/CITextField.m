//
//  CITextField.m
//  CIAppliance
//
//  Created by Di Chen on 9/15/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CITextField.h"

@implementation CITextField

@dynamic delegate;

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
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

 - (void) deleteBackward
{
    NSRange selectedRange = [self selectedRange];
    if (selectedRange.location == 0 && selectedRange.length == 0){
        if([self.delegate respondsToSelector:@selector(textFieldDidHitBackspaceWithEmptyText:)]){
            [self.delegate textFieldDidHitBackspaceWithEmptyText:self];
        }
    }
    
    [super deleteBackward];
}

- (BOOL)keyboardInputShouldDelete:(UITextField *)textField {
    BOOL shouldDelete = YES;
    
    if ([UITextField instancesRespondToSelector:_cmd]) {
        BOOL (*keyboardInputShouldDelete)(id, SEL, UITextField *) = (BOOL (*)(id, SEL, UITextField *))[UITextField instanceMethodForSelector:_cmd];
        
        if (keyboardInputShouldDelete) {
        
            NSRange selectedRange = [textField selectedRange];
            if ((selectedRange.location == 0 && selectedRange.length == 0) && [[[UIDevice currentDevice] systemVersion] intValue] >= 8) {
                [textField deleteBackward];
            }
            
            shouldDelete = keyboardInputShouldDelete(self, _cmd, textField);
        }
    }

    
    return shouldDelete;
}
@end
