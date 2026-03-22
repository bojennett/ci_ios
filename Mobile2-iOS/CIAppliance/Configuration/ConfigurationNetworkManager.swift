//
//  ConfigurationNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class ConfigurationNetworkManager: NSObject {

    func requestVitalThresholdWithCustomerId(customerId :Int, patientId: String, success: (thresholdDict :[[String:AnyObject]]) -> Void, failure: (error :NSError?) -> Void) -> Void {
        
        let path = "api/\(customerId)/thresholds/\(patientId)"
        
        let parameters = ["mode":"Aggregate"]
        
        httpClient.vitalsGET(path, parameters: parameters, start: nil, retry: nil,

            success: {
                (task: NSURLSessionDataTask, result: AnyObject?) -> Void in
                
                guard let response = result as? [String : AnyObject] else {
					
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"]))//TODO: change this later
                    return
                }
				
				guard let data = response["Results"] as? [[String: AnyObject]] else {
					
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"]))//TODO: change this later
					return
				}
				
                success(thresholdDict: data)
            
                
            }, failure:  {
                (task: NSURLSessionDataTask?, error: NSError) -> Void in
                
                failure(error: error)
                
        })
        
    }
	
	func requestPatientWithCustomerId(customerId: Int, patientId: String, handler: (success: Bool, patient: Patient?) -> Void) -> Void {
		
		patientManager.requestPatientWithCustomerId(customerId, patientId: patientId, handler: {
			
			(success: Bool, patient: Patient?, error: NSError?) in
			handler(success: success, patient: patient)
		})
	}
	
	private let patientManager = PatientNetworkManager()
	
	private var httpClient: HTTPClient {
		
		return HTTPClient.sharedHTTPClient
	}
}
