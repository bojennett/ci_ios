//
//  UserProperty.h
//  KSPSDK
//
//  Created by Di Chen on 11/1/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


@interface UserProperty : NSManagedObject

@property (nonatomic, retain) NSString * propertyUid;
@property (nonatomic, retain) NSString * userUid;
@property (nonatomic, retain) NSString * value;
@property (nonatomic, retain) NSString * uid;

@end
