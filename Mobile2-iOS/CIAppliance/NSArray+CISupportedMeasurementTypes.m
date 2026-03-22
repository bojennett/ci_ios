//
//  NSArray+CISupportedMeasurementTypes.m
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/18/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import "NSArray+CISupportedMeasurementTypes.h"

@implementation NSArray (CISupportedMeasurementTypes)

+(NSArray *)FetchSupportedMeasurements
{
    NSArray *SupportedMeasurements = [NSArray arrayWithObjects:
                                      @"BP Cuff",
                                      @"Glucometer",
                                      @"Pulse Oximeter",
                                      @"Spirometer",
                                      @"Thermometer",
                                      @"Pedometer",
                                      @"Weight Scale",
                                      nil];
    return SupportedMeasurements;
}

@end
