//
//  KSPUser.h
//  KSPSDK
//
//  Created by Di Chen on 8/20/14.
//  Copyright (c) 2014 Apsima, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@interface KSPUser : NSManagedObject

@property (nonatomic, retain) NSString * email;
@property (nonatomic, retain) NSString * fullName;
@property (nonatomic, retain) NSData * imageData;
@property (nonatomic, retain) NSDate * timeJoined;
@property (nonatomic, retain) NSString * uid;
@property (nonatomic, retain) NSString * username;
@property (nonatomic, retain) NSNumber * userType;
@property (nonatomic, retain) NSDate * timeModified;
@property (nonatomic, retain) NSString * status;

@end
