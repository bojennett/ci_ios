//
//  KSPNotification.h
//  KSPSDK
//
//  Created by Di Chen on 10/23/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@interface KSPNotification : NSManagedObject

@property (nonatomic, retain) NSString * ownerUid;
@property (nonatomic, retain) NSString * content;
@property (nonatomic, retain) NSNumber * isRead;
@property (nonatomic, retain) NSString * description_;
@property (nonatomic, retain) NSString * templateUid;
@property (nonatomic, retain) NSData * thumbnail;
@property (nonatomic, retain) NSDate * timeExpired;
@property (nonatomic, retain) NSDate * timeModified;
@property (nonatomic, retain) NSDate * timeStarted;
@property (nonatomic, retain) NSString * title;
@property (nonatomic, retain) NSString * uid;

@end
