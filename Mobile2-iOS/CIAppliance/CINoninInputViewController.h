//
//  CINoninInputViewController.h
//  CIAppliance
//
//  Created by Keith Thomas on 4/7/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    CIProcessStateNPOInstruction = 1,
    CIProcessStateNPOConnecting = 2,
    CIProcessStateNPOMeasuring = 3,
    CIProcessStateNPOMeasurementComplete = 4,
    CIProcessStateNPOErrorNoBluetooth = 5,
    CIProcessStateNPOErrorFingerNotInserted = 6,
    CIProcessStateNPOMeasurementCompleteAndDisconnected = 7,
    CIProcessStateNPOErrorLowBattery = 8,
    CIProcessStateNPOErrorDeviceNotDetectedTimeout = 9
} CIProcessStateNoninPulseOxType;


@protocol CINoninInputViewControllerDelegate;
@protocol CINoninPulseOxHealthSessionDelegate;

@interface CINoninInputViewController : CISubViewControllerBase

@property (nonatomic, assign) CIMeasurementType measurementType;
@property (nonatomic, assign) BOOL isHealthSession;
@property (nonatomic, weak) id<CINoninInputViewControllerDelegate> delegate;
@property (weak, nonatomic) IBOutlet CIButton *doneButton;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *cancelButton;
@property (weak, nonatomic) IBOutlet UILabel *pulseLabel;
@property (weak, nonatomic) IBOutlet UIView *satUnderline;
@property (weak, nonatomic) IBOutlet UILabel *satLabel;
@property (weak, nonatomic) IBOutlet UILabel *statusLabel;

@property (weak, nonatomic) IBOutlet UILabel *satUnitLabel;
@property (weak, nonatomic) IBOutlet UILabel *satTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *pulseUnitLabel;
@property (weak, nonatomic) IBOutlet UILabel *pulseTitleLabel;

@property (weak, nonatomic) IBOutlet UIView *pulseUnderline;
@property (weak, nonatomic) IBOutlet UIImageView *handImage;
@property (weak, nonatomic) IBOutlet UIToolbar *bottomToolbar;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (nonatomic, strong, nullable) NSNumber *isfromHealthSession;
@property (nonatomic , strong) CIManualMeasurement *cancelledmeasurement;

@property (weak, nonatomic) IBOutlet UIView *errorTimeoutExplanation;
@property (weak,nonatomic) id<CINoninPulseOxHealthSessionDelegate> HealthSessionDelegate;

- (IBAction)donePressed:(id)sender;
- (IBAction)cancelPressed:(id)sender;

@end

@protocol CINoninInputViewControllerDelegate <NSObject>

- (void) noninInputController:(CINoninInputViewController*)controller didCompleteWithMeasurement:(NSString*)measurementUid;

@end

@protocol CINoninPulseOxHealthSessionDelegate <NSObject>

-(void)NoninPulseOxdidcapturemeasurment:(CIMeasurement *)measurement;
-(void)NoninPulseOxdidCancelMeasurment:(CIManualMeasurement *)cancelledmeasurement;

@end
