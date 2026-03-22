//
//  KSPPropertyOption.h
//  KSPSDK
//
//  Created by Di Chen on 11/1/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class KSPProperty;

@interface KSPPropertyOption : NSManagedObject

@property (nonatomic, retain) NSString * description_;
@property (nonatomic, retain) NSNumber * typeValue;
@property (nonatomic, retain) NSString * uid;
@property (nonatomic, retain) KSPProperty *property;

@end
