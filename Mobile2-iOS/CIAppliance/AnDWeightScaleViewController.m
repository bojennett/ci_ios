//
//  AnDWeightScaleViewController.m
//  CIAppliance
//
//  Created by Bill Johnson on 2/14/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "AnDWeightScaleViewController.h"
#import "ADWeightScale.h"
#import "ANDBLEDefines.h"
#import "ANDDevice.h"
#import "WCTime.h"
#import "CIVitalSignInputViewController.h"

@interface AnDWeightScaleViewController () <ANDDeviceDelegate>

@property ANDDevice *device;
//@property NSString *type;
@property Boolean haveWeightScale;
@property (weak, nonatomic) IBOutlet UILabel *instructionTextLabelOutlet;
@property (weak, nonatomic) IBOutlet UIButton *doneButtonOutlet;
@property (weak, nonatomic) IBOutlet UIButton *backButtonOutlet;
@property (weak, nonatomic) IBOutlet UIView *weightPanelOutlet;
@property (weak, nonatomic) IBOutlet UILabel *weightMeasurementTextLabelOutlet;

@end

@implementation AnDWeightScaleViewController
{
    NSTimer *deviceNotFoundTimer;
}


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.haveWeightScale = NO;
    [self startTimer];
}

- (void)viewWillAppear:(BOOL)animated
{
    NSLog(@"viewWillAppear");
    
    self.doneButtonOutlet.hidden = YES;
    self.backButtonOutlet.hidden = NO;;
    self.weightPanelOutlet.hidden = YES;
    
    self.device = [ANDDevice new];
    [self.device controlSetup];
    self.device.delegate = self;
    if (self.device.activePeripheral.state != CBPeripheralStateConnected) {
        if (self.device.activePeripheral) {
            self.device.peripherials = nil;
        }
        [self.device findBLEPeripherals];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)doneButtonActionOC:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)backButtonAction:(id)sender {
    if ([_isfromHealthSession isEqual:@1]) {
        
        _cancelledmeasurement = [[CIManualMeasurement alloc] init];
        
        NSDate* dateCaptured =  [NSDate date];
        
        
        _cancelledmeasurement.type = CIMeasurementTypeWeight;
        _cancelledmeasurement.value1 = -9999.99;
        _cancelledmeasurement.value2 = -9999.99;;
        _cancelledmeasurement.value3 = -9999.99;;
        _cancelledmeasurement.value4 = -9999.99;;
        _cancelledmeasurement.dateCaptured = dateCaptured;
        
        [self.delegate WeightScaledidCancelMeasurment:_cancelledmeasurement];
        

    }
    else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (void) gotDevice:(CBPeripheral *)peripheral
{
    if (peripheral.name != nil) {
        if ([peripheral.name rangeOfString:@"A&D_UC-352"].location != NSNotFound) {
            NSLog(@"ws - %@", peripheral.name);
            self.haveWeightScale = YES;
            [self.device connectPeripheral:peripheral];
        }
    }
}

- (void) deviceReady
{
    NSLog(@"deviceReady called ");
    if (self.haveWeightScale) {
        ADWeightScale *ws = [[ADWeightScale alloc] initWithDevice:self.device];
        NSLog(@"WS Device");
        [ws setTime];
        [ws readMeasurement];
    }
}


- (void)gotWeight:(NSDictionary *)data
{
    NSLog(@"gotWeight");
    [self.device.CM cancelPeripheralConnection:self.device.activePeripheral];
    [self.device findBLEPeripherals];
    NSString *now = [WCTime printDateTimeWithDateNow:savingType];
    NSString *fixedTime = [WCTime convertDateTimeToFixedFormat:now];
    
    // WCJ change here to always divide by 100.  In 'didUpdateValueForCharacteristic' we adjust older scale value by 10
    double weight = [[data valueForKey:@"weight"] doubleValue];
    NSString* wtUnit = [data valueForKey:@"unit"];
    ADWeightScale *ws = [[ADWeightScale alloc] initWithMT:fixedTime
                                                      MRT:fixedTime
                                                   Weight:[NSString stringWithFormat:@"%0.1f", weight]
                                                     Unit:[data valueForKey:@"unit"]
                                                      Bmi:@"00"
                                                      UID:@"00"
                                                      isM:@"0"];
    self.doneButtonOutlet.hidden = NO;
    self.backButtonOutlet.hidden = YES;
    [self clearTimer];
    
    self.instructionTextLabelOutlet.text = @"Measurement complete! \n\nPress Done to continue.";
    self.weightMeasurementTextLabelOutlet.text = [NSString stringWithFormat:@"%.1f %@", weight, wtUnit];
    self.weightPanelOutlet.hidden = NO;
    
    // convert to LB if in KG & in HS
    if ([wtUnit isEqualToString:@"kg"]) {
        double doubleWeight = weight;
        double adjustedWeight = doubleWeight * 2.20462;
        weight = adjustedWeight;
        //wtUnit = @"lb";       // unneeded
    }

    BOOL fromHS = ([_isfromHealthSession  isEqual: @1]) ? YES : NO;

    CIApplianceManager* manager = [[CIAppDelegate sharedDelegate] applianceManager];
    CIMeasurement *WSmeasurment = [manager saveWeightDeviceMeasurement:weight dateCaptured:[NSDate date] isfromhealthsession:fromHS];
    [manager uploadAdHocMeasurements];

    if ([self.isfromHealthSession isEqual:@1]) {
        [self.delegate AnDWeightScaledidcapturemeasurment:WSmeasurment];
    }
//    else{
//        [self.navigationController popToViewController:_callingController animated:YES];
//    }

}



#pragma mark timer

- (void) startTimer;
{
    [self clearTimer];
    deviceNotFoundTimer = [NSTimer scheduledTimerWithTimeInterval:45 target:self selector:@selector(timeExpired) userInfo:nil repeats:NO];
}

- (void) timeExpired;
{
    self.instructionTextLabelOutlet.text = @"A weight measurement has not been received from the A&D scale.  Please step on the scale and follow the instructions.";
    [self clearTimer];
}

- (void) clearTimer;
{
    if (deviceNotFoundTimer != nil) {
        [deviceNotFoundTimer invalidate];
    }
    deviceNotFoundTimer = nil;
}

@end

