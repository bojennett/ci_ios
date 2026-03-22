//
//  CIMainHeaderView.h
//  CIAppliance
//
//  Created by Di Chen on 9/18/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol CIMainHeaderViewDelegate <NSObject>

- (void) mainHeaderViewDidHomeButtonPressed;
- (void) mainHeaderViewDidLogoTapped;

@end

@interface CIMainHeaderView : UIView

@property (nonatomic, assign) BOOL showHomeIcon;
@property (nonatomic, retain) NSString* title;
@property (nonatomic, retain) NSString* greeting;
@property (nonatomic, assign) BOOL isConnected;
@property (nonatomic, retain) NSString *logEventBaseName;

@property (nonatomic, weak) id<CIMainHeaderViewDelegate> delegate;

@end


