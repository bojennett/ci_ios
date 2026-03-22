//
//  KSPProperty.h
//  KSPSDK
//
//  Created by Di Chen on 11/1/13.
//  Copyright (c) 2014 Apsima. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@class KSPPropertyOption;

@interface KSPProperty : NSManagedObject

@property (nonatomic, retain) NSString * defaultValue;
@property (nonatomic, retain) NSString * description_;
@property (nonatomic, retain) NSString * name;
@property (nonatomic, retain) NSNumber * type;
@property (nonatomic, retain) NSString * uid;
@property (nonatomic, retain) NSSet *options;
@end

@interface KSPProperty (CoreDataGeneratedAccessors)

- (void)addOptionsObject:(KSPPropertyOption *)value;
- (void)removeOptionsObject:(KSPPropertyOption *)value;
- (void)addOptions:(NSSet *)values;
- (void)removeOptions:(NSSet *)values;

@end
