//
//  AFHTTPSessionManager+MultipartPUT.m
//  CIAppliance
//
//  Created by Igor Vasilev on 3/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import "AFHTTPSessionManager+MultipartPUT.h"


@implementation AFHTTPSessionManager (MultipartPUT)

- (NSURLSessionDataTask* _Nullable) PUT:(NSString* _Nonnull)URLString
							 parameters:(id _Nullable)parameters
			  constructingBodyWithBlock:(void (^ _Nullable)(id<AFMultipartFormData> _Nonnull formData))block
								success:(void (^ _Nullable)(NSURLSessionDataTask* _Nonnull task, id _Nullable responseObject))success
								failure:(void (^ _Nullable)(NSURLSessionDataTask* _Nullable task, NSError* _Nonnull responseObject))failure
{
	return [self PUT:URLString parameters:parameters constructingBodyWithBlock:block progress:nil success:success failure:failure];
}

- (NSURLSessionDataTask* _Nullable) PUT:(NSString* _Nonnull)URLString
							 parameters:(id _Nullable)parameters
			  constructingBodyWithBlock:(void (^ _Nullable)(id <AFMultipartFormData> _Nonnull formData))block
							   progress:(void (^ _Nullable)(NSProgress* _Nonnull uploadProgress))uploadProgress
								success:(void (^ _Nullable)(NSURLSessionDataTask* _Nonnull task, id _Nullable responseObject))success
								failure:(void (^ _Nullable)(NSURLSessionDataTask* _Nullable task, NSError* _Nonnull error))failure;
{
	NSError *serializationError = nil;
	NSMutableURLRequest *request = [self.requestSerializer multipartFormRequestWithMethod:@"PUT" URLString:[[NSURL URLWithString:URLString relativeToURL:self.baseURL] absoluteString] parameters:parameters constructingBodyWithBlock:block error:&serializationError];
	if (serializationError) {
		if (failure) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wgnu"
			dispatch_async(self.completionQueue ?: dispatch_get_main_queue(), ^{
				failure(nil, serializationError);
			});
#pragma clang diagnostic pop
		}
		
		return nil;
	}
	
	__block NSURLSessionDataTask *task = [self uploadTaskWithStreamedRequest:request progress:uploadProgress completionHandler:^(NSURLResponse * __unused response, id responseObject, NSError *error) {
		if (error) {
			if (failure) {
				failure(task, error);
			}
		} else {
			if (success) {
				success(task, responseObject);
			}
		}
	}];
	
	[task resume];
	
	return task;
}

@end
