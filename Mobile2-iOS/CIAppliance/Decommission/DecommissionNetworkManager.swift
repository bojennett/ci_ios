//
//  DecommissionNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class DecommissionNetworkManager: NSObject {
	
	func asknoledgeDecommissionWithCustomerId(customerId: Int, deviceId: String, completion: (success: Bool, error: NSError?) -> Void) {
		
		let parameters: [String : AnyObject] =
		[
			"status": "Acknowledged"
		]
		
		decommissionWithCustomerId(customerId, deviceId: deviceId, parameters: parameters, completion: completion)
	}
	
	func startDecommissionWithCustomerId(customerId: Int, deviceId: String, completion: (success: Bool, error: NSError?) -> Void) {

		let parameters: [String : AnyObject] =
		[
			"status": "Started"
		]
		
		decommissionWithCustomerId(customerId, deviceId: deviceId, parameters: parameters, completion: completion)
	}
	
	func completeDecommissionWithCustomerId(customerId: Int, deviceId: String, completion: (success: Bool, error: NSError?) -> Void) {

		let parameters: [String : AnyObject] =
		[
			"status": "Completed"
		]
		
		decommissionWithCustomerId(customerId, deviceId: deviceId, parameters: parameters, completion: {
			
			(success: Bool, error: NSError?) in
			
			self.httpClient.cleanup()
			completion(success: success, error: error)
		})
	}
	
	private func decommissionWithCustomerId(customerId: Int, deviceId: String, parameters: [String: AnyObject], completion: (success: Bool, error: NSError?) -> Void) {

		/*
		POST decommission with {device service}/api/{customerId}/decommission/{deviceId}
		*/
		httpClient.devicePOST("api/\(customerId)/decommission/\(deviceId)", parameters: parameters, start: nil, retry: nil,
			
			success: {
				
				(task: NSURLSessionDataTask, response: AnyObject?) in
				completion(success: true, error: nil)
			},
			
			failure: {
				
				(task: NSURLSessionDataTask?, error: NSError) in
				completion(success: false, error: error)
		})
	}

	private var httpClient: HTTPClient {
		
		return HTTPClient.sharedHTTPClient
	}
}
