//
//  PatientNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

/**
This is a service-specific (patient) network manager that can be used from multiple number of different module-specific network managers
*/
import UIKit

class PatientNetworkManager: NSObject {

	func requestPatientWithCustomerId(customerId: Int, patientId: String, handler: (success: Bool, patient: Patient?, error: NSError?) -> Void) -> Void {
		
		httpClient.patientGET("api/\(customerId)/\(patientId)", parameters: nil, start: nil, retry: nil,
			
			success: {
				
				(task: NSURLSessionDataTask, result: AnyObject?) -> Void in

				guard let response = result as? [String : AnyObject] else {
					
					handler(success: false, patient: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid server response"]))//TODO: to be refactored
					return
				}
				
				let dateFormatter = self.httpClient.dateOfBirthFormatter
				guard let patient = Patient(networkResponse: response, dateOfBirthFormatter: dateFormatter) else {
					
					handler(success: false, patient: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid server response"]))//TODO: to be refactored
					return
				}
				
				handler(success: true, patient: patient, error: nil)
			},
			
			failure: {
				
				(task: NSURLSessionDataTask?, error: NSError) in
				
				print("PatientNetworkManager requestPatient: \(error)")
				
				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
						print(string)
					}
				}
				
				handler(success: false, patient: nil, error: error)
		})
	}
	
	private var httpClient: HTTPClient {
		
		return HTTPClient.sharedHTTPClient
	}
}
