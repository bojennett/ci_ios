//
//  CIHealthSession+API.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/7/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

extension CIHealthSession {
	
	/**
	POSTS session results to the server
	
	- Parameter patientId: The patient Id to request
	- Parameter customerId: The customer Id to use in the API call
	- Paremeter completionHandler: hander to call after completion
	*/
	func postComplete(patientId: String, customerId: Int,
		completionHandler: (success: Bool, error: NSError?)->Void) {

		let path = "api/" + String(customerId) + "/sessions/" + patientId
		let params = toDictionary()
		let identifier = objectID
        
        print("path is + \(path)")
        print("params are + \(params)")
        print("sessionID is  + \(identifier)")
        
			
		HTTPClient.sharedHTTPClient.vitalsPOST(path, parameters: params, start: nil, retry: nil,

			success: {
				
				(task: NSURLSessionDataTask, response: AnyObject?) -> Void in
				
				MagicalRecord.saveWithBlock( {

					(context: NSManagedObjectContext!) -> Void in

					/*
					Retrieve the session
					*/
					let session = try? context.existingObjectWithID(identifier)

					if let session = session as? CIHealthSession {
						
                        session.submissionDate = NSDate()
                    }
					

				}, completion: {
					
					(success, error) -> Void in
					completionHandler(success: true, error: nil)
				})
			},
			failure: {
				
				(task: NSURLSessionDataTask?, error: NSError) -> Void in
				
				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData,
					let body = NSString(data:data, encoding: NSUTF8StringEncoding) {
						CLSLogv("postComplete failed for %@", getVaList([path]))
                        print(body);
				}
				
				// TODO: Do we really want to attempt resubmission? Could be broken data.
				
				completionHandler(success: false, error: error)
			}
		)
	}
	
	/**
	POSTS session results to the server
	
	- Parameter patientId: The patient Id to request
	- Parameter customerId: The customer Id to use in the API call
	- Paremeter completionHandler: hander to call after completion
	*/
	func postAdherence(patientId: String, customerId: Int, status: String,
		completionHandler: (success: Bool, error: NSError?)->Void) {
	
		guard let calendarId = calendarItem?.event?.identifier,
		let dueDate = calendarItem?.scheduleDate else {
			completionHandler(success: false, error: NSError(domain:"CIHealthSessionErrorDomain", code:0, userInfo:[NSLocalizedDescriptionKey : "Unable to retrieve calendar identifier for the session"]))
			return
		}

		let path = "api/" + String(customerId) + "/patient/" + patientId + "/calendar/" + calendarId + "/adherences"

		var parameters : [String:String] = ["DueUtc": dueDate.toUtcString(), "Status": status]
			
		if identifier != nil {
			parameters["HealthSessionId"] = identifier!
		}

		CLSLogv("Posting adherecne to %@ with %@", getVaList([path, parameters]))

		HTTPClient.sharedHTTPClient.patientPUT(path, parameters: parameters, start: nil, retry: nil,

			success: {
				
				(task: NSURLSessionDataTask, response: AnyObject?) -> Void in
				completionHandler(success: true, error: nil)
			},
			failure: {
				
				(task: NSURLSessionDataTask?, error: NSError) -> Void in
				
				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
						print("Failure: request to \(path) with \(parameters) resulted in \(string)")
					}
				}
				
				completionHandler(success: false, error: error)
			}
		)
	}
}