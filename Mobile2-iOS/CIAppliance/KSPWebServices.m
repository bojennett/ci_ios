//
//  KSPWebServices.m
//  CIAppliance
//
//  Created by Di Chen on 9/11/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "KSPWebServices.h"

#define CREATE_TAG_PART @"%@api/tags"
#define CREATE_TAG_DATA @"{\"name\":\"%@\", \"data\":\"%@\"}"

@implementation KSPWebServices

+ (void) createTagWithPatientId:(NSString*)patientId completion:(void(^)(BOOL success, id data, NSError* error))completion
{
    NSString* data = [NSString stringWithFormat:@"{'SearchText':'%@'}", patientId];
    
    NSURL* url = [NSURL URLWithString:[NSString stringWithFormat:CREATE_TAG_PART, [KSPAPISettings sharedSettings].endPoint]];

    NSString *requestBody = [NSString stringWithFormat:CREATE_TAG_DATA, patientId, data];
    
    [KSPWebServiceBase connectWithUrl:url method:POST_METHOD requestBody:requestBody completion:completion];
}

@end
