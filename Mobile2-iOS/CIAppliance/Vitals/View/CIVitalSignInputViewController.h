//
//  CIVitalSignInputViewController.h
//  CIAppliance
//
//  Created by Oren Leavitt on 3/9/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CISubViewControllerBase.h"


@class CITextField;
@class CIManualMeasurement;


@protocol CIVitalSignInputViewControllerDelegate;


@interface CIVitalSignInputViewController : CISubViewControllerBase

@property (nonatomic, assign) CIMeasurementType measurementType;
@property (nonatomic, weak) id<CIVitalSignInputViewControllerDelegate> _Nullable delegate;

@property (strong, nonatomic, nullable) IBOutlet UIView *inputGroup1;
@property (strong, nonatomic, nullable) IBOutlet CITextField *textField1;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelMeasurment1;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelUom1;

@property (strong, nonatomic, nullable) IBOutlet UIView *inputGroup2;
@property (strong, nonatomic, nullable) IBOutlet CITextField *textField2;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelMeasurment2;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelUom2;

@property (strong, nonatomic, nullable) IBOutlet UIView *inputGroup3;
@property (strong, nonatomic, nullable) IBOutlet CITextField *textField3;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelMeasurment3;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelUom3;

@property (strong, nonatomic, nullable) IBOutlet UIView *inputGroup4;
@property (strong, nonatomic, nullable) IBOutlet CITextField *textField4;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelMeasurment4;
@property (strong, nonatomic, nullable) IBOutlet UILabel *labelUom4;

@property (strong, nonatomic, nullable) IBOutlet UILabel *labelErrorMessage;

@property (strong, nonatomic, nullable) IBOutlet CIButton *nextButton;
@property (strong, nonatomic, nullable) IBOutlet CIButton *backButton;
@property (nonatomic , strong) CIManualMeasurement *cancelledmeasurement;


@end


@protocol CIVitalSignInputViewControllerDelegate <NSObject>

- (void) vitalSignInputController:(CIVitalSignInputViewController* _Nonnull)controller didCompleteWithMeasurement:(CIManualMeasurement* _Nonnull)measurement;
- (void) vitalSignInputControllerDidCancel:(CIVitalSignInputViewController* _Nonnull)controller;

@end


@interface CIManualMeasurement : NSObject

@property(nonatomic, assign) CIMeasurementType type;

@property(nonatomic, assign) double value1;
@property(nonatomic, assign) double value2;
@property(nonatomic, assign) double value3;
@property(nonatomic, assign) double value4;

@property(nonatomic, strong) NSDate* _Nonnull dateCaptured;

@end
