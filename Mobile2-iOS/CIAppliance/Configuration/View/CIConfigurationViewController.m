//
//  CIConfigurationViewController.m
//  CIAppliance
//
//  Created by Oren Leavitt on 3/30/15.
//  Copyright (c) 2015 OdysseyInc, LLC. All rights reserved.
//

#import "CIConfigurationViewController.h"
#import "CINotificationConfigurationViewController.h"
#import "CISettings.h"

@interface CIConfigurationViewController ()

@end

@implementation CIConfigurationViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}

- (void) viewWillAppear:(BOOL)animated
{
    [Flurry logEvent:@"Vitals_Configuration_Screen"];
    [self loadSettings];
}

- (void) loadSettings
{
    [self setWirelessManual:_weightWireless manual:_weightManual fromOption:[CISettings getVitalOptions:CIMeasurementTypeWeight]];
    [self setWirelessManual:_bpWireless manual:_bpManual fromOption:[CISettings getVitalOptions:CIMeasurementTypeBloodPressure]];
    [self setWirelessManual:_sugarWireless manual:_sugarManual fromOption:[CISettings getVitalOptions:CIMeasurementTypeBloodSugar]];
    [self setWirelessManual:_oxWireless manual:_oxManual fromOption:[CISettings getVitalOptions:CIMeasurementTypeOxygen]];
    [self setWirelessManual:_tempWireless manual:_tempManual fromOption:[CISettings getVitalOptions:CIMeasurementTypeTemperature]];
    [self setWirelessManual:_peakWireless manual:_peakManual fromOption:[CISettings getVitalOptions:CIMeasurementTypePeakFlow]];
}

- (void) setWirelessManual:(UISwitch*)switchWireless manual:(UISwitch*)switchManual fromOption:(CIVitalOptionsType)option
{
    [self setCheck:switchWireless state:option & CIVitalOptionsWireless];
    [self setCheck:switchManual state:option & CIVitalOptionsManual];
}

- (void) setCheck:(UISwitch*)sw state:(BOOL)state
{
    [sw setOn:state];
}

- (void) saveSettings
{
    [CISettings setVitalOptions:CIMeasurementTypeWeight options:[self getWirelessManual:_weightWireless manual:_weightManual]];
    [CISettings setVitalOptions:CIMeasurementTypeBloodPressure options:[self getWirelessManual:_bpWireless manual:_bpManual]];
    [CISettings setVitalOptions:CIMeasurementTypeBloodSugar options:[self getWirelessManual:_sugarWireless manual:_sugarManual]];
    [CISettings setVitalOptions:CIMeasurementTypeOxygen options:[self getWirelessManual:_oxWireless manual:_oxManual]];
    [CISettings setVitalOptions:CIMeasurementTypeTemperature options:[self getWirelessManual:_tempWireless manual:_tempManual]];
    [CISettings setVitalOptions:CIMeasurementTypePeakFlow options:[self getWirelessManual:_peakWireless manual:_peakManual]];
}

- (CIVitalOptionsType) getWirelessManual:(UISwitch*)switchWireless manual:(UISwitch*)switchManual
{
    int option = 0;
    
    if ([self getCheck:switchWireless])
        option |= CIVitalOptionsWireless;
    if ([self getCheck:switchManual])
        option |= CIVitalOptionsManual;
    
    NSLog(@"option: %d", option);
    return option;
}

- (BOOL) getCheck:(UISwitch*)sw
{
    return [sw isOn];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) onGoNotificationConfiguration
{
    CINotificationConfigurationViewController* confirmationView = (CINotificationConfigurationViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CINotificationConfigurationViewController"];
    
    self.navigationController.viewControllers = [NSArray arrayWithObjects:confirmationView, nil];
}

- (IBAction)onNextButtonPressed:(id)sender
{
    [self saveSettings];
    [self onGoNotificationConfiguration];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
