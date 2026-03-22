//
//  CIPeripheralCategoryCell.m
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/19/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "CIPeripheralCategoryCell.h"

@implementation CIPeripheralCategoryCell

-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
  
    if (self) {
        _vendorLabel = [[UILabel alloc] initWithFrame:CGRectMake(230,5,100,40)];
        [_vendorLabel setFont:[UIFont fontWithName:@"Arial-BoldMT" size:15]];
        _vendorLabel.backgroundColor=[UIColor clearColor];
        _vendorLabel.numberOfLines=0;
        [self addSubview:_vendorLabel];

    }
    return self;
}

@end
