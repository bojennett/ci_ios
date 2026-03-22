//
//  CIActivationBirthDateView.m
//  CIAppliance
//
//  Created by Di Chen on 9/16/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIActivationBirthDateView.h"

#define MAX_LENGTH_LIMIT 1

#define GROUP_MARGIN_LEFT 150
#define GROUP_WIDTH 215
#define GROUP_HEIGHT 53
#define GROUP_LABEL_HEIGHT 35
#define GROUP_LABEL_FONTSIZE 18

#define ITEM2_MARGIN_LEFT 75
#define ITEM4_MARGIN_LEFT 40
#define ITEM_WIDTH 35
#define ITEM_HEIGHT 45

#define ITEM4_COUNT 4
#define ITEM2_COUNT 4
#define GROUP_COUNT 3

@interface CIActivationBirthDateView()<UITextFieldDelegate, CITextFieldDelegate>
{
    NSString* text;
    NSString* month;
    NSString* date;
    NSString* year;
    NSString* birthDate;
}

@end
@implementation CIActivationBirthDateView

- (id) initWithCoder:(NSCoder *)aDecoder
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
    _groups = [[NSMutableArray alloc] init];
    for (int i = 0; i < GROUP_COUNT; i++) {
        UIView* group = [self createGroupWithGroupIndex:i];
        [_groups addObject:group];
        [self addSubview:group];
        
        UILabel* label = [self createGroupLabelWithGroupIndex:i];
        [self addSubview:label];
    }
    
    _items = [[NSMutableArray alloc] init];
    
    NSString* lastEntry = [SSKeychain passwordForService:CACHE_ACTIVATION_BIRTHDATE account:KEYCHAIN_ACCOUNT];
    
    for(int i = 0; i < ITEM2_COUNT + ITEM4_COUNT; i++){
        
        int groupIndex = (i < ITEM2_COUNT) ? i/2 : 2;
        
        UIView* group = [_groups objectAtIndex:groupIndex];
        
        UITextField* textField = [self createTextFieldWithItemIndex:i];
        
        if(lastEntry){
            NSString* t = [lastEntry substringWithRange:NSMakeRange(i,1)];
            
            if(![t isEqualToString:@"_"]){
                textField.text = t;
                
                if(i == ITEM2_COUNT + ITEM4_COUNT - 1){
                    textField.returnKeyType = UIReturnKeyGo;
                }
            }
        }
        
        [_items addObject:textField];
        [group addSubview:textField];
    }
    
    [self commonInit];
}

- (UIView*) createGroupWithGroupIndex:(int)groupIndex
{
    int groupGap = (int)(1024 - GROUP_MARGIN_LEFT * 2 - GROUP_WIDTH * GROUP_COUNT)/(GROUP_COUNT - 1);
    
    UIView* group = [[UIView alloc] initWithFrame:CGRectMake(GROUP_MARGIN_LEFT + groupIndex * (groupGap + GROUP_WIDTH), 0, GROUP_WIDTH, GROUP_HEIGHT)];
    
    group.layer.cornerRadius = 10.0f;
    group.layer.masksToBounds = YES;
    group.layer.borderColor = [[UIColor colorWithRed:0.753 green:0.753 blue:0.753 alpha:1] CGColor];
    group.layer.borderWidth = 1;
    
    UIImageView* imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, GROUP_WIDTH, GROUP_HEIGHT)];
    [imageView setImage:[[UIImage imageNamed:@"TextField.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(27, 1, 27, 1)]];
    [group addSubview:imageView];
    
    return group;
}

- (UILabel*) createGroupLabelWithGroupIndex:(int)groupIndex
{
    int groupGap = (int)(1024 - GROUP_MARGIN_LEFT * 2 - GROUP_WIDTH * GROUP_COUNT)/(GROUP_COUNT - 1);
    
    UILabel* label = [[UILabel alloc] initWithFrame:CGRectMake(GROUP_MARGIN_LEFT + groupIndex * (groupGap + GROUP_WIDTH), GROUP_HEIGHT, GROUP_WIDTH, GROUP_LABEL_HEIGHT)];
    
    [label setFont:[UIFont systemFontOfSize:GROUP_LABEL_FONTSIZE]];
    [label setTextAlignment:NSTextAlignmentCenter];
    //Frech Langauge Convert - Om Bhagwan
    NSLocale *currentLocale = [NSLocale currentLocale];  // get the current locale.
    NSString *countryCode = [currentLocale objectForKey:NSLocaleCountryCode];
   
    NSLog(@"%@",countryCode);

    //Check For English Lagauage or Frech Langauge ---- Om Bhagwan
    if([countryCode isEqualToString:@"ES"])
    {
        
        text = NSLocalizedString(@"Day", nil);
        if(groupIndex == 1)
        {
            //Frech Langauge Convert - Om Bhagwan
            text = NSLocalizedString(@"Month", nil);
        }
        else if (groupIndex == 2){
            //Frech Langauge Convert - Om Bhagwan
            text = NSLocalizedString( @"Year", nil);
        }
    }
    else
    {
        text = NSLocalizedString(@"Month", nil);
        if(groupIndex == 1)
        {
            //Frech Langauge Convert - Om Bhagwan
            text = NSLocalizedString(@"Day", nil);
        }
        else if (groupIndex == 2){
            //Frech Langauge Convert - Om Bhagwan
            text = NSLocalizedString( @"Year", nil);
        }

    }
    
    [label setText:text];
    
    return label;
}

- (UITextField*) createTextFieldWithItemIndex:(int)index
{
    int itemCountPerGroup = (index < ITEM2_COUNT) ? 2 : 4;
    int itemIndexInGroup = (index < ITEM2_COUNT) ? index % 2 : (index - ITEM2_COUNT) % 4;
    
    int marginLeft = (index < ITEM2_COUNT) ? ITEM2_MARGIN_LEFT : ITEM4_MARGIN_LEFT;
    int itemGap = (int)(GROUP_WIDTH - marginLeft * 2 - ITEM_WIDTH * itemCountPerGroup)/(itemCountPerGroup - 1);
    
    CITextField* textField = [[CITextField alloc] initWithFrame:CGRectMake(marginLeft + itemIndexInGroup * (itemGap + ITEM_WIDTH), (GROUP_HEIGHT - ITEM_HEIGHT)/2, ITEM_WIDTH, ITEM_HEIGHT)];
    
    [textField setFont:[UIFont systemFontOfSize:30]];
    [textField setPlaceholder:@"_"];
    [textField setDelegate:self];
    [textField setTextAlignment:NSTextAlignmentCenter];
    [textField setKeyboardType:UIKeyboardTypeNumberPad];
    [textField setReturnKeyType:UIReturnKeyNext];
    [textField setAutocorrectionType:UITextAutocorrectionTypeNo];
    
    textField.inputAssistantItem.trailingBarButtonGroups = @[];
    textField.inputAssistantItem.leadingBarButtonGroups = @[];

    [textField addTarget:self action:@selector(onFocused:) forControlEvents:UIControlEventEditingDidBegin];
    
    if(itemIndexInGroup < ITEM2_COUNT + ITEM4_COUNT - 1){
        [textField addTarget:self action:@selector(onNext:) forControlEvents:UIControlEventEditingDidEndOnExit];
    }
    else{
        [textField addTarget:self action:@selector(onDone:) forControlEvents:UIControlEventEditingDidEndOnExit];
    }
    
    return textField;
}

- (IBAction) onNext:(id)sender
{
    [self goNext];
}

- (void) goNext
{
    NSInteger index = [_items indexOfObject:_currentTextField];
    
    if(index < ITEM2_COUNT + ITEM4_COUNT - 1){
        [self setFocusAtIndex:index + 1];
    }
    else{
        [self complete];
    }
}

- (IBAction) onFocused:(id)sender
{
    _currentTextField = sender;
}

- (IBAction) onDone:(id)sender
{
    [self complete];
}

- (NSDate*) birthDate
{

    NSLocale *currentLocale = [NSLocale currentLocale];  // get the current locale.

    NSString *countryCode = [currentLocale objectForKey:NSLocaleCountryCode];
  //  Check For English Lagauage or Frech Langauge ---- Om Bhagwan
    if([countryCode isEqualToString:@"ES"])
    {
        date = [NSString stringWithFormat:@"%@%@", [[_items objectAtIndex:0] text], [[_items objectAtIndex:1] text]];
        month = [NSString stringWithFormat:@"%@%@", [[_items objectAtIndex:2] text], [[_items objectAtIndex:3] text]];
        year = [NSString stringWithFormat:@"%@%@%@%@", [[_items objectAtIndex:4] text], [[_items objectAtIndex:5] text], [[_items objectAtIndex:6] text], [[_items objectAtIndex:7] text]];
        birthDate = [NSString stringWithFormat:@"%@-%@-%@T00:00:00+0000", date, month, year];
    }
    else
    {
        month = [NSString stringWithFormat:@"%@%@", [[_items objectAtIndex:0] text], [[_items objectAtIndex:1] text]];
        date = [NSString stringWithFormat:@"%@%@", [[_items objectAtIndex:2] text], [[_items objectAtIndex:3] text]];
        year = [NSString stringWithFormat:@"%@%@%@%@", [[_items objectAtIndex:4] text], [[_items objectAtIndex:5] text], [[_items objectAtIndex:6] text], [[_items objectAtIndex:7] text]];
        birthDate = [NSString stringWithFormat:@"%@-%@-%@T00:00:00+0000", year, month, date];
    }
   
    [self cacheLastEntry];
	
	static NSDateFormatter* birthdateFormatter;
	static dispatch_once_t onceToken;
    
     if([countryCode isEqualToString:@"ES"])
     {
         
         dispatch_once(&onceToken, ^{
             birthdateFormatter = [[NSDateFormatter alloc] init];
             NSLocale* enUSPOSIXLocale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
             birthdateFormatter.locale = enUSPOSIXLocale;
             birthdateFormatter.dateFormat = @"dd-MM-yyyy'T'HH:mm:ssZ";
             birthdateFormatter.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
         });
     }
    else
    {
        dispatch_once(&onceToken, ^{
            birthdateFormatter = [[NSDateFormatter alloc] init];
            NSLocale* enUSPOSIXLocale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
            birthdateFormatter.locale = enUSPOSIXLocale;
            birthdateFormatter.dateFormat = @"yyyy-MM-dd'T'HH:mm:ssZ";
            birthdateFormatter.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
        });


    }
    
	return [birthdateFormatter dateFromString:birthDate];
    
}

- (NSString*) lastEntry
{
    NSString* code = @"";
    for (UITextField* textField in _items) {
        NSString* t = textField.text;
        if (t.length <= 0) {
            t = @"_";
        }
        code = [code stringByAppendingString:t];
    }
    
    return code;
}

- (void) cacheLastEntry
{    
    [SSKeychain setPassword:[self lastEntry] forService:CACHE_ACTIVATION_BIRTHDATE account:KEYCHAIN_ACCOUNT];
}

- (void) complete
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.delegate activationBirthDateView:self didCompleteWithBirthDate:[self birthDate]];
}

- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
    if (_isComplete && [string isEqualToString:@"\n"]) {
        // Handle the Go button.
        return YES;
    }
    
    if (string.length > 0) {
        // Make sure string is alphanumeric
        NSString *str = string;
        NSCharacterSet *alphaSet = [NSCharacterSet characterSetWithCharactersInString:@"0123456789"];
        if ([[str stringByTrimmingCharactersInSet:alphaSet] isEqualToString:@""]) {
            textField.text = [string substringToIndex:1];
            [self shouldGoNext];
        }
    }
    else {
        textField.text = @"";
    }
    
    [self checkCompleteness];
    [self checkNextStep];
    
    return NO;
}

- (void) textFieldDidHitBackspaceWithEmptyText:(CITextField *)textField
{
    [self goPreviousAndBackspace];
}

@end
