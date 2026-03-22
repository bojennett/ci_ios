//
//  ProductInfoVC.h
//  CIAppliance
//
//  Created by Nugeni on 19/01/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ProductInfoVC : UIViewController
- (IBAction)hyperLinkbutton:(id)sender;
@property (weak, nonatomic) IBOutlet UILabel *addressLbl;
@property (weak, nonatomic) IBOutlet UILabel *version;

@end
