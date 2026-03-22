//
//  CIDNSResolver.m
//  CIAppliance
//
//  Created by Igor Vasilev on 1/5/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

#import "CIDNSResolver.h"
#include <resolv.h>


@implementation CIDNSResolver

- (void) fetchTXTRecordsForHost:(nonnull NSString*)host
		  withCompletionHandler:(void(^_Nonnull)( NSDictionary<NSString*, NSString*>* _Nonnull ))handler
{
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		
		NSMutableDictionary* result = [NSMutableDictionary dictionary];
		
		// declare buffers / return array
		NSMutableArray *answers = [NSMutableArray new];
		u_char answer[1024];
		ns_msg msg;
		ns_rr rr;
		
		// initialize resolver
		res_init();
		
		// send query. res_query returns the length of the answer, or -1 if the query failed
		int rlen = res_query([host cStringUsingEncoding:NSUTF8StringEncoding], ns_c_in, ns_t_txt, answer, sizeof(answer));
		
		if(rlen == -1)
		{
			handler(result.copy);
			return;
		}
		
		// parse the entire message
		if(ns_initparse(answer, rlen, &msg) < 0)
		{
			handler(result.copy);
			return;
		}
		
		// get the number of messages returned
		int rrmax = rrmax = ns_msg_count(msg, ns_s_an);
		
		// iterate over each message
		for(int i = 0; i < rrmax; i++)
		{
			// parse the answer section of the message
			if(ns_parserr(&msg, ns_s_an, i, &rr))
			{
				handler(result.copy);
				return;
			}
			
			// obtain the record data
			const u_char *rd = ns_rr_rdata(rr);
			
			// the first byte is the length of the data
			size_t length = rd[0];
			
			// create and save a string from the C string
			NSString *record = [[NSString alloc] initWithBytes:(rd + 1) length:length encoding:NSUTF8StringEncoding];
			[answers addObject:record];
		}
		
		for(NSString* pair in answers)
		{
			NSArray* components = [pair componentsSeparatedByString:@"="];
			if(components.count == 2)
			{
				NSString* key = components[0];
				NSString* value = components[1];
				result[key] = value;
			}
		}
		
		handler(result.copy);
	});
}

@end
