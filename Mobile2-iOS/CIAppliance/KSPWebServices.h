//
//  KSPWebServices.h
//  CIAppliance
//
//  Created by Di Chen on 9/11/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface KSPWebServices : NSObject

+ (void) createTagWithPatientId:(NSString*)patientId completion:(void(^)(BOOL success, id data, NSError* error))completion;
@end
