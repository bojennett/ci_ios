//
//  KSPWebServiceBase.h
//  KSPSDK
//
//  Created by Di Chen on 9/6/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

typedef void (^WebServiceCompletionBlock)(BOOL, id, NSError*);

#define CONTENT_TYPE_KEY @"Content-Type"
#define CONTENT_TYPE_JSON @"application/json;charset=utf-8"

#define ACCEPT_HEADER_KEY @"Accept"
#define ACCEPT_HEADER_VALUE @"application/vnd.apsima.api-1.0+json"

#define SESSIONID_COOKIE @".ASPXAUTH"

@interface KSPWebServiceBase : NSObject

- (id)init;
- (id)initWithCompleteBlock:(WebServiceCompletionBlock)completionBlock;

+ (NSHTTPCookie*) getSessionCookie;

+ (void) connectWithUrl:(NSURL *)url method:(NSString*)method requestBody:(NSString*)requestBody completion:(void (^)(BOOL success, id data, NSError* error))completion;

+ (void) connectWithUrl:(NSURL *)url method:(NSString*)method streamData:(NSData*)streamData completion:(void (^)(BOOL success, id data, NSError* error))completion;

+ (NSData*) sendSynchronousRequestWithUrl:(NSURL*)url method:(NSString*)method requestBody:(NSString*)requestBody returningRespose:(NSURLResponse**)response error:(NSError**)error;
@end
