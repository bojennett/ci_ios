//
//  UOMHelper.m
//  CIAppliance
//
//  Created by Bill Johnson on 3/2/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "UOMHelper.h"



@implementation UOMHelper


+ (int)getDefaultUOMIndexForKey:(NSString *)keyName;
{
    int segIndex = 0;
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSNumber *segment = [defaults objectForKey:keyName];
    if (segment != nil) {
        segIndex = [segment integerValue];
    }
    return segIndex;
}

// if selected unit is not = 0 (lbs) then convertto lbs
+ (double)getWeightValueInLB:(NSNumber*)valueInLb unitIndex:(int)segment;
{
    double weightValue = [valueInLb doubleValue];
    if (segment != UOM_DEFAULT_UOM) {
        double convertedWeightValue = weightValue * 2.20462;        // convert Kg to Lb
        //double convertedWeightValue = weightValue * 2.204;        // convert Kg to Lb
        weightValue = convertedWeightValue;
    }
    return weightValue;
}

// if selected unit is not = 0 (mg/dL) then convert to mg/dL
+ (double)getGlucoseValueInMgdl:(NSNumber*)valueInMGDL unitIndex:(int)segment;
{
    double glucoseValue = [valueInMGDL doubleValue];
    if (segment != UOM_DEFAULT_UOM) {
        double convertedGlucoseValue = glucoseValue * 18;        // convert mmol/L to mg/dL
        glucoseValue = convertedGlucoseValue;
    }
    return glucoseValue;
}

// if selected unit is not = 0 (F) then convert to F
+ (double)getTemperatureValueInF:(NSNumber*)valueInF unitIndex:(int)segment;
{
    double temperatureValue = [valueInF doubleValue];
    if (segment != UOM_DEFAULT_UOM) {
        double convertedTempValue1 = temperatureValue * 9;        // convert C to F
        double convertedTempValue2 = convertedTempValue1 / 5;
        double convertedTempValue3 = convertedTempValue2 + 32;
        temperatureValue = convertedTempValue3;
    }
    return temperatureValue;
}


// convert to specified UOM from default if necessary
+ (double)convertWeightValueToUOM:(NSNumber*)valueInLb unitIndex:(int)segment;
{
    double weightValue = [valueInLb doubleValue];
    if (segment != UOM_DEFAULT_UOM) {
        double convertedWeightValue = weightValue / 2.20462;        // convert Lb to Kg
        //double convertedWeightValue = weightValue / 2.204;        // convert Lb to Kg
        weightValue = convertedWeightValue;
    }
    return weightValue;
}

// convert to specified UOM from default if necessary
+ (double)convertGlucoseValueToUOM:(NSNumber*)valueInMGDL unitIndex:(int)segment;
{
    double glucoseValue = [valueInMGDL doubleValue];
    if (segment != UOM_DEFAULT_UOM) {
        double convertedGlucoseValue = glucoseValue / 18;        // convert mg/dL to mmol/L
        glucoseValue = convertedGlucoseValue;
    }
    return glucoseValue;
}

// convert to specified UOM from default if necessary
+ (double)convertTemperatureValueToUOM:(NSNumber*)valueInF unitIndex:(int)segment;
{
    double temperatureValue = [valueInF doubleValue];
    if (segment != UOM_DEFAULT_UOM) {
        double convertedTempValue1 = temperatureValue - 32;
        double convertedTempValue2 = convertedTempValue1 * 5;
        double convertedTempValue3 = convertedTempValue2 / 9;        // convert F to C
        temperatureValue = convertedTempValue3;
    }
    return temperatureValue;
}


+ (NSString*)convertWeightValueToString:(NSNumber*)valueInLb;
{
    NSString* reading = nil;
    int segIndex = [self getSegmentFromKey: UOM_USERDEFAULT_KEY_WEIGHT];
    
    double weight = [self convertWeightValueToUOM:valueInLb unitIndex:segIndex];
    if (segIndex == UOM_DEFAULT_UOM) {
        reading = [NSString stringWithFormat:@"%.1f", weight];
    } else {
        reading = [NSString stringWithFormat:@"%.2f", weight];
    }
    return reading;
}


+ (NSString*)convertGlucoseValueToString:(NSNumber*)valueInMGDL;
{
    int segIndex = [self getSegmentFromKey: UOM_USERDEFAULT_KEY_GLUCOSE];
    
    NSString* reading = nil;
    double glucose = [UOMHelper convertGlucoseValueToUOM:valueInMGDL unitIndex:segIndex];
    if (segIndex == UOM_DEFAULT_UOM) {
        reading = [NSString stringWithFormat:@"%.0f", glucose];
    } else {
        reading = [NSString stringWithFormat:@"%.1f", glucose];
    }
    return reading;
}


+ (NSString*)convertTemperatureValueToString:(NSNumber*)valueInF;
{
    int segIndex = [self getSegmentFromKey: UOM_USERDEFAULT_KEY_TEMP];
    
    double temp = [UOMHelper convertTemperatureValueToUOM:valueInF unitIndex:segIndex];
    return [NSString stringWithFormat:@"%.1f", temp];
}


+ (int)getSegmentFromKey:(NSString *)keyName
{
    int segIndex = 0;
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSNumber *segment = [defaults objectForKey:keyName];
    if (segment != nil) {
        segIndex = [segment integerValue];
    }
    return segIndex;
}


@end
