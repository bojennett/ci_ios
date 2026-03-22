//
//  SODeviceInfo.h
//  SmartOneKit-Playground
//
//  Created by Tereshkin Sergey on 02/10/15.
//  Copyright © 2015 MIR. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>

@interface SODeviceInfo : NSObject

@property (nonatomic, strong) NSString *deviceID; //Unique identifier of the device
@property (nonatomic, strong) NSString *name;
@property (nonatomic, strong) NSString *protocol; //protocol supported by the device
@property (nonatomic, strong) NSString *serialNumber;
@property (nonatomic, strong) NSNumber *RSSI; //signal strenght in Db of the device

@end
