//
//  CIBluetoothResultsViewController.h
//  CIAppliance
//
//  Created by Joshua Ryan on 5/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>


@class CIBluetoothResultsViewController;


@protocol CIBluetoothResultsViewControllerDelegate <NSObject>

- (void) bluetoothResultsViewControllerDidFinishWithRetakeReading:(CIBluetoothResultsViewController* _Nonnull)controller;

-(void)bluetoothResultsViewControllerDidFinishWithMeasurement:(CIMeasurement* _Nonnull)measurement;

@end


@interface CIBluetoothResultsViewController : UIViewController

@property(nonatomic, nullable, weak) id<CIBluetoothResultsViewControllerDelegate> delegate;
@property(nonatomic, assign, nullable) UIViewController* callingController;
@property (nonatomic, assign , nullable) NSNumber *isfromHSorAdHoc;

- (void) applyMeasurement:(NSDictionary* _Nonnull)measurement;

@end



