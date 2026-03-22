//
//  SODevice.h
//  SmartOneKit-Playground
//
//  Created by Tereshkin Sergey on 02/10/15.
//  Copyright © 2015 MIR. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>
#import "SODeviceInfo.h"
#import "SOResults.h"

@class SODevice;

@protocol SODeviceDelegate <NSObject>
//---------------------------------------
// ATTENTION: remember that any delegate method of SODevice (as any other SmartOneKit class) will be called simultaneously for each active viewcontroller that is a delegate of it (and, of course, has implemented that method). This because of the multiple delegation pattern used
//---------------------------------------

@required
/*!
 *  @method soDevice:didUpdateFlowValue:isFirstPackage:
 *
 *  @param soDevice         The device providing this information.
 *  @param value            The measured flow value in cL
 *  @param isFirstPackage   It is == YES when the received value (flow) is the first one of the test
 *
 *  @discussion             This method is invoked each time a flow value is received.
 *
 */
-(void)soDevice:(SODevice *)soDevice didUpdateFlowValue:(float)value isFirstPackage:(BOOL) isFirstPackage;


/*!
 *  @method soDevice:didUpdateResults:
 *
 *  @param soDevice         The device providing this information.
 *  @param results          It includes the measured values (Peak Flow, FEV1, Time to Peak Flow, Extrapolated Volume and Quality code)
 *
 *  @discussion             This method is invoked each time a complete expiration manouver (at least 1 second) is taken.
 *
 */
-(void)soDevice:(SODevice *)soDevice didUPdateResults:(SOResults *)results;


/*!
*  @method soDeviceDidRestartTest:
*
*  @param soDevice         The device providing this information.
*
*  @discussion             This method is invoked with a delay after that soDevice:didUpdateResults: has been fired
*                          It is meant to be used to reset your graphical interface between expiration manouvers without sending the command to stop and (re)start the test
*
*/
-(void)soDeviceDidRestartTest:(SODevice *)soDevice;


/*!
 *  @method soDeviceDidStopTest:
 *
 *  @param soDevice         The device providing this information.
 *
 *  @discussion             This method is invoked when the device has stopped the test after a timeout because of user inactivity.
 *                          After this method is fired, noone of the delegated methods will be fired anymore:
 *                          {soDevice:didUpdateFlowValue:isFirstPackage:, soDevice:didUpdateResults:, soDevice:didUpdateResults:, soDeviceDidRestartTest:, soDeviceDidStopTest:}
 *
 */
-(void)soDeviceDidStopTest:(SODevice *)soDevice;

@optional
-(void)soDevice:(SODevice *)soDevice didUpdateLastCommandStatus:(BOOL) isSucceded;

@end

@interface SODevice : NSObject

@property (nonatomic, strong) SODeviceInfo *deviceInfo;
@property (nonatomic) NSInteger batteryLevel;
@property (nonatomic) NSInteger volumeStep;
@property (nonatomic, strong) NSString *softwareVersion;
@property (nonatomic, strong) NSString *bluetoothVersion;

-(instancetype)initWithID:(id)reganam;


/*!
 *  @method addDelegate:
 *
 *  @param delegate         to receive the instance of the delagated object
 *
 *  @discussion             This method is invoked to subscribe as a delegate of SODevice
 *
 */
-(void)addDelegate:(id<SODeviceDelegate>) delegate;


/*!
 *  @method removeDelegate:
 *
 *  @param delegate         to receive the instance of the delagated object
 *
 *  @discussion             This method is invoked to unsubscribe as a delegate of SODevice
 *
 */
-(void)removeDelegate:(id<SODeviceDelegate>) delegate;

/*!
 *  @method startTest:
 *
 *
 *  @discussion             This method is invoked to start the test
 *
 */
-(void)startTest;


/*!
 *  @method stopTest:
 *
 *
 *  @discussion             This method is invoked to stop the test
 *
 */
-(void)stopTest;

@end
