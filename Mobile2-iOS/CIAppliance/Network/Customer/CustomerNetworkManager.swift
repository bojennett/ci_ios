//
//  CustomerNetworkManager.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CustomerNetworkManager: NSObject {
    
    func checkInWithCustomer(customerId :Int, deviceId :String, handler: (success: Bool, error: NSError?) -> Void) -> Void {
        
        let path = "api/\(customerId)/devices/\(deviceId)/checkin"
        
        HTTPClient.sharedHTTPClient.devicePUT(path, parameters: [], start: nil, retry: nil,
            
            success: {
                (task: NSURLSessionDataTask, result: AnyObject?) -> Void in
                
                handler(success: true, error: nil)
            
            }, failure: {
                
                (task: NSURLSessionDataTask?, error: NSError) in
                
                print("CustomerNetworkManager checkIn: \(error)")
                
                if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
                    if let string = String(data: data, encoding: NSASCIIStringEncoding) {
                        print(string)
                    }
                }
                
                handler(success: false, error: error)
        })
    }

}
