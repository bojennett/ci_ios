//
//  SOResults.h
//  SmartOneKit-Playground
//
//  Created by Tereshkin Sergey on 02/10/15.
//  Copyright © 2015 MIR. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface SOResults : NSObject

@property (nonatomic) int pef_cLs; //Peak Flow in Centileters per seconds
@property (nonatomic) int fev1_cL; //Forced Expiratory Volume after 1 second in Centiliters
@property (nonatomic) int fvc_cL; //Forced Expiratory Capacity in Centiliters
@property (nonatomic) float fev1_fvc_pcnt; //Fev1% in percentage
@property (nonatomic) int qualityCode; //code of the qulity (acceptability) message  to display
@property (nonatomic) int eVol_mL; //Extrapolated volume in Milliliters
@property (nonatomic) int pefTime_sec; // time (in seconds) to reach the Peak Flow value

@end
