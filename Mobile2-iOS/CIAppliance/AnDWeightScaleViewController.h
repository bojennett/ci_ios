//
//  AnDWeightScaleViewController.h
//  CIAppliance
//
//  Created by Bill Johnson on 2/14/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol AnDWeightScaleViewControllerMeasurement

-(void)AnDWeightScaledidcapturemeasurment:(nonnull CIMeasurement *)measurement;
-(void)WeightScaledidCancelMeasurment:(CIManualMeasurement *)measurement;

@end


@interface AnDWeightScaleViewController : UIViewController

@property(nonatomic, weak, nullable) id<AnDWeightScaleViewControllerMeasurement> delegate;
@property(nonatomic, assign) UIViewController* _Nullable callingController;
@property (nonatomic, strong, nullable) NSNumber *isfromHealthSession;
@property (nonatomic , strong) CIManualMeasurement *cancelledmeasurement;


@end
