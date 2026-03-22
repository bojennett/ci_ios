//
//  CIHomeViewController.h
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CIMainHeaderView.h"


@protocol HomeModule;


@interface CIHomeViewController : UIViewController

@property(nonatomic, copy) NSString* _Nullable caringNote;
@property(nonatomic, weak) id<HomeModule> _Nullable homePresenter;

@end
