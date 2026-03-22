//
//  CIBluetoothReadingViewController.m
//  CIAppliance
//
//  Created by Igor Vasilev on 5/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import "CIBluetoothReadingViewController.h"
#import "CIBluetoothResultsViewController.h"
#import "CIVitalSignViewController.h"
#import "NSData+Hex.h"
#import "ANDDevice.h"
#import "ADBloodPressure.h"
#import "CIVitalSignInputViewController.h"


/*
 The error system must be redone
 */
#define BLUETOOTH_COMMUNICATION_DOMAIN		@"CIBluetoothReadingErrorDomain"
#define INVALID_BUFFER_CODE					172

#define READING_TIMEOUT						(5.0 * 60.0)//5 minutes

@interface CIBluetoothReadingViewController () <ANDDeviceDelegate>

@property (nonatomic, strong) ANDDevice *device;
@property (nonatomic, strong) NSMutableDictionary *devices;
@property (nonatomic,strong) NSMutableDictionary *measurementData;
@property NSString *type;

@end
@implementation CIBluetoothReadingViewController


/*
 A&D Device may message us about an error with special values on its main characteristics - check if this is the case
 */
-(void)viewDidLoad
{
    self.device = [ANDDevice new];
    [self.device controlSetup];
    self.device.delegate = self;
    
    if (self.device.activePeripheral.state != CBPeripheralStateConnected) {
        if (self.device.activePeripheral) self.device.peripherials = nil;
        [self.device findBLEPeripherals];
    }
    
}

//-(void)viewWillAppear:(BOOL)animated
//{
//    self.device = [ANDDevice new];
//    [self.device controlSetup];
//    self.device.delegate = self;
//    
//    if (self.device.activePeripheral.state != CBPeripheralStateConnected) {
//        if (self.device.activePeripheral) self.device.peripherials = nil;
//        [self.device findBLEPeripherals];
//    }
//    
//}

-(void)viewWillAppear:(BOOL)animated
{
//    self.device = [ANDDevice new];
//    [self.device controlSetup];
//    self.device.delegate = self;
//    
//    if (self.device.activePeripheral.state != CBPeripheralStateConnected) {
//        if (self.device.activePeripheral) self.device.peripherials = nil;
//        [self.device findBLEPeripherals];
//    }
//
    [self.device findBLEPeripherals];
}

- (void)gotDevice:(CBPeripheral *)peripheral
{
    NSLog(@"peripheral name is %@", peripheral.name);
    if ([peripheral.name rangeOfString:@"A&D"].location != NSNotFound) {
        if (![self.devices objectForKey:peripheral.name]) {
            if (peripheral.name != nil) {
                self.devices = [[NSMutableDictionary alloc]init];
                [self.devices setValue:peripheral forKey:peripheral.name];
            }
        }
    }
    
    if (self.devices.count > 0) {
        CBPeripheral *device = [self.devices allValues].firstObject;
        [self.device connectPeripheral:device];
    }
    
}

- (void) showMeasurement:(NSDictionary*)measurement
{
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"CIBluetoothReading" bundle:nil];
    CIBluetoothResultsViewController *vc = [storyboard instantiateViewControllerWithIdentifier:@"CIBluetoothResultsViewController"];
    vc.callingController = self.callingController;
    vc.isfromHSorAdHoc = self.isfromHealthSession;
    vc.delegate = (CIBluetoothReadingViewController *)self;
    [vc applyMeasurement:measurement];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void) showError:(NSError*)error
{
    NSString* message;
    
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    [self presentViewController:alert animated:YES completion:NULL];
}

- (void) deviceReady
{
    self.device.connectionStats = @"Connected";
    ADBloodPressure *bp = [[ADBloodPressure alloc] initWithDevice:self.device];
    [bp setTime];
    [bp readMeasurementForSetup];
    [self.device readDeviceInformation];
}

- (void) gotActivity:(NSData *)data
{
    [self.device.CM cancelPeripheralConnection:self.device.activePeripheral];
    [self.device findBLEPeripherals];
}

- (void)gotBloodPressure:(NSDictionary *)data
{
    _measurementData = [[NSMutableDictionary alloc]initWithDictionary:data];
    
    //  HHM-651 - map error values to back button
    if ([[_measurementData valueForKey:@"systolic"] isEqual:@2047] & [[_measurementData valueForKey:@"diastolic"] isEqual:@2047]) {
        [self returnToCallingController];
    } else {
        
    [self.device.CM cancelPeripheralConnection:self.device.activePeripheral];
    [self.device findBLEPeripherals];
    [self showMeasurement:_measurementData];
    }
}

-(void)bluetoothResultsViewControllerDidFinishWithMeasurement:(CIMeasurement* _Nonnull)measurement
{
    if ([self.isfromHealthSession isEqual:@1]) {
        [self.delegate BluetoothDevicedidcapturemeasurment:measurement];
    }
    else{
        [self.navigationController popToViewController:_callingController animated:YES];
    }
    
}

- (IBAction)backButtonPressed:(id)sender {
    [self returnToCallingController];
}

- (void) returnToCallingController {
    if ([_isfromHealthSession isEqual:@1]) {

        _cancelledmeasurement = [[CIManualMeasurement alloc] init];
        NSDate* dateCaptured =  [NSDate date];

        _cancelledmeasurement.type = CIMeasurementTypeBloodPressure;
        _cancelledmeasurement.value1 = -9999.99;
        _cancelledmeasurement.value2 = -9999.99;;
        _cancelledmeasurement.value3 = -9999.99;;
        _cancelledmeasurement.value4 = -9999.99;;
        _cancelledmeasurement.dateCaptured = dateCaptured;
        
        [self.delegate BPCuffdidCancelMeasurment:_cancelledmeasurement];

    }
    else{
        if (self.callingController) {
            [self.navigationController popToViewController:self.callingController animated:YES];
        } else {
            [self.navigationController popToRootViewControllerAnimated:YES];
        }
    }
}

@end



