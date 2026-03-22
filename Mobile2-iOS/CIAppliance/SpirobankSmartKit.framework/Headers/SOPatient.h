//
//  Patient.h
//  Predicted
//
//  Created by Sviluppo1_Local on 05/02/15.
//  Copyright (c) 2015 Marco Fiaschini. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SOResults.h"

typedef enum : NSUInteger {
    SOEthnicGroupCaucasian = 18,
    SOEthnicGroupAfricanAmerican = 19,
    SOEthnicGroupNorthEastAsian = 20,
    SOEthnicGroupSouthEastAsian = 21,
    SOEthnicGroupOther = 22,
    SOEthnicGroupNotDefined = 18
} SOEthnicGroup;

typedef enum : NSUInteger {
    SOGenderMale = 0,
    SOGenderFemale = 1
} SOGender;

typedef enum : NSUInteger {
    SOQualityMessageDontEsitate = 0,
    SOQualityMessageBlowOutFaster = 1,
    SOQualityMessageBlowOutLonger = 2,
    SOQualityMessageAbruptEnd = 3,
    SOQualityMessageGoodBlow = 4,
    SOQualityMessageDontStartTooEarly =  5,
    SOQualityMessageAvoidCoughing = 6,
    SOQualityMessageGoodSession = 7
} SOQualityMessage;


@interface SOPatient : NSObject

@property (nonatomic) NSString *origine;
@property (nonatomic) NSDate *dateOfBirth;
@property (nonatomic) unsigned char ethnicCode;
@property (nonatomic) unsigned char gender;
@property (nonatomic) unsigned int predictedCode;

@property (nonatomic) double height;
@property (nonatomic) double weight;
@property (nonatomic) double age;
@property (nonatomic) double peakFlowTargetValue;
@property (nonatomic) double fev1TargetValue;
@property (nonatomic) double fvcTargetValue;
@property (nonatomic) double fev1_fvc_TargetValue;
@property (nonatomic) double predictedArea;
@property (nonatomic) double pefPersonal;
@property (nonatomic) double fev1Personal;
@property (nonatomic) double fvcPersonal;
@property (nonatomic) double fvc_fvc_Personal;
@property (nonatomic) double xPEF; // x value (volume) of the predicted PEF.

@property (nonatomic) int difficultyLevel;  // difficulty level of the test
                                            // 100 = expected difficulty
                                            // < 100 = easier than normal
                                            // > 100 = harder than normal

@property (nonatomic) NSString *Quality_bits;

-(instancetype)initWithAge:(float) age
                     height:(float) height
                     weight:(float) weight
                     ethnic:(SOEthnicGroup) ethnic
                     gender:(SOGender) gender;


/*!
 *  @method sharedPatient:
 *
 *
 *  @discussion             This method must be invoked only after having instantiate the SOPatient using initWithAge:height:weight:ethnic:gender:
 *                          It retrievs the existing instance of SOPatient
 *
 */
+(instancetype) sharedPatient;


/*!
 *  @method actualPercentageOfTargetWithFlow:volumeStep:isFirstPackage:
 *
 *  @param flow             use the flow value received from method {@link soDevice:didUpdateFlowValue:isFirstPackage:}
 *  @param volumeStep       get this value from SODevice
 *  @param isFirstPackage   It is == YES when the received value (flow) is the first one of the test
 *
 *  @discussion             This method is invoked to get the percentage of target reached with the flow passed as parameter
 *
 */
-(float) actualPercentageOfTargetWithFlow:(float) flow volumeStep:(NSInteger) volumeStep isFirstPackage:(BOOL)isFirstPackage;


/*!
 *  @method actualPercentageOfTargetWithFlow:volumeStep:isFirstPackage:
 *
 *  @param flow             use the flow value received from method {@link soDevice:didUpdateFlowValue:isFirstPackage:}
 *  @param volumeStep       get this value from SODevice
 *  @param isFirstPackage   It is == YES when the received value (flow) is the first one of the test
 *
 *  @discussion             This method is invoked to get the percentage of target that was expected to be reached with the flow passed as parameter
 *
 */
-(float) predictedPercentageOfTargetWithFlow:(float) flow volumeStep:(NSInteger) volumeStep isFirstPackage:(BOOL)isFirstPackage;


/*!
 *  @method qualityMessageForResults:
 *
 *  @param results          The results received from the method {@link soDevice:didUpdateResults:}
 *
 *  @discussion             This method is invoked to get the quality message code.
 *
 *
 *
 */
-(SOQualityMessage) qualityMessageForResults:(SOResults *) results;

@end
