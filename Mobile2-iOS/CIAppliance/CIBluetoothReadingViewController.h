
//
//  CIBluetoothReadingViewController.h
//  CIAppliance
//
//  Created by Igor Vasilev on 5/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CIBluetoothResultsViewController.h"

@class CIBluetoothReadingViewController;

@protocol CIBluetoothReadingViewControllerDelegate

-(void)BluetoothDevicedidcapturemeasurment:(CIMeasurement *)measurement;
-(void)BPCuffdidCancelMeasurment:(CIManualMeasurement *)measurement;

@end


@interface CIBluetoothReadingViewController : UIViewController <CIBluetoothResultsViewControllerDelegate>

@property(nonatomic, weak, nullable) id<CIBluetoothReadingViewControllerDelegate> delegate;
@property(nonatomic, assign) UIViewController* _Nullable callingController;
@property (nonatomic, strong, nullable) NSNumber *isfromHealthSession;
@property (nonatomic , strong) CIManualMeasurement *cancelledmeasurement;


@end


