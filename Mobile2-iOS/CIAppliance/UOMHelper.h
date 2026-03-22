//
//  UOMHelper.h
//  CIAppliance
//
//  Created by Bill Johnson on 3/2/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UOMHelper : NSObject

+ (int)getDefaultUOMIndexForKey:(NSString *)keyName;

+ (double)getWeightValueInLB:(NSNumber*)valueInLb unitIndex:(int)segment;
+ (double)getGlucoseValueInMgdl:(NSNumber*)valueInMGDL unitIndex:(int)segment;
+ (double)getTemperatureValueInF:(NSNumber*)valueInF unitIndex:(int)segment;

+ (double)convertWeightValueToUOM:(NSNumber*)valueInLb unitIndex:(int)segment;
+ (double)convertGlucoseValueToUOM:(NSNumber*)valueInMGDL unitIndex:(int)segment;
+ (double)convertTemperatureValueToUOM:(NSNumber*)valueInF unitIndex:(int)segment;

+ (NSString*)convertWeightValueToString:(NSNumber*)valueInLb;
+ (NSString*)convertGlucoseValueToString:(NSNumber*)valueInMGDL;
+ (NSString*)convertTemperatureValueToString:(NSNumber*)valueInF;

@end
