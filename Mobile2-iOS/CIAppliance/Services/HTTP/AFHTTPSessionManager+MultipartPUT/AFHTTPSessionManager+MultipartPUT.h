//
//  AFHTTPSessionManager+MultipartPUT.h
//  CIAppliance
//
//  Created by Igor Vasilev on 3/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

/**
 This category is intended to provide the multipart-upload functionality for PUT requests, similarly to that for POST requests is provided by AFHTTPSessionManager by default
 */
#import <AFNetworking/AFNetworking.h>


@interface AFHTTPSessionManager (MultipartPUT)

- (NSURLSessionDataTask* _Nullable) PUT:(NSString* _Nonnull)URLString
							parameters:(id _Nullable)parameters
			 constructingBodyWithBlock:(void (^ _Nullable)(id<AFMultipartFormData> _Nonnull formData))block
							   success:(void (^ _Nullable)(NSURLSessionDataTask* _Nonnull task, id _Nullable responseObject))success
							   failure:(void (^ _Nullable)(NSURLSessionDataTask* _Nullable task, NSError* _Nonnull responseObject))failure;

- (NSURLSessionDataTask* _Nullable) PUT:(NSString* _Nonnull)URLString
							parameters:(id _Nullable)parameters
			 constructingBodyWithBlock:(void (^ _Nullable)(id <AFMultipartFormData> _Nonnull formData))block
							  progress:(void (^ _Nullable)(NSProgress* _Nonnull uploadProgress))uploadProgress
							   success:(void (^ _Nullable)(NSURLSessionDataTask* _Nonnull task, id _Nullable responseObject))success
							   failure:(void (^ _Nullable)(NSURLSessionDataTask* _Nullable task, NSError* _Nonnull error))failure;

@end
