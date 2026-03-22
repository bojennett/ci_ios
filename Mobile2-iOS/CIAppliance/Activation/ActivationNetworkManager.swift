//
//  ActivationNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/4/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation


class ActivationNetworkManager: NSObject {

	/**
	Activation Code, is needed for activation procedure only
	*/
	var activationCode: String?

	/**
	Resolve the root URL to retrieve DNS TXT Records, which contain base URLs for services
	*/
	func applyRootURL(rootURL: NSURL?, withCompletion completion: (serviceURLs: HTTPServiceURLs) -> Void) -> Void {

		retrieveServiceURLsForRootURL(rootURL, withCompletion: {
			
			(serviceURLs: HTTPServiceURLs) in

			self.applyServiceURLs(serviceURLs)

			completion(serviceURLs: serviceURLs)
		})
	}
	
	func applyServiceURLs(serviceURLs: HTTPServiceURLs) -> Void {

		httpClient.applyServiceURLs(serviceURLs)
	}

	/**
	1. Call activation API (part of the Device service)
	2. In case of successful activation set the retrieved certificate
	*/
	func activateWithDateOfBirth(dateOfBirth: NSDate,
		CSR: String,
		systemVersion: String,
		deviceInfo: String,
		deviceId: NSUUID?,
		success: (certificatePEM: String, customerId: Int, patientId: String, deviceId: NSUUID?) -> Void, failure: (error: NSError) -> Void) -> Void {

		guard let code = activationCode else {

			let error = NSError(domain: "", code: 0, userInfo: ["reason" : "invalid Activation Code"])//change this later
			failure(error: error)
			return
		}
		
		guard let _ = httpClient.deviceServiceURL else {

			let error = NSError(domain: "", code: 0, userInfo: ["reason" : "invalid root URL"])//change this later
			failure(error: error)
			return
		}
		
		/*
		Make an API request for activation
		*/
		var parameters: [String : AnyObject] =
		[
			"code" : code,
			"dob" : httpClient.dateOfBirthFormatter.stringFromDate(dateOfBirth),
			"csr" : CSR,
			"deviceType" : systemVersion,
			"deviceModel" : deviceInfo
		]
		if let deviceId = deviceId {
			parameters["deviceId"] = deviceId
		}
		
		httpClient.devicePOST("api/activation", parameters: parameters, handleAuthorization: false, start: nil, retry: nil,

			success:
			{
				(task: NSURLSessionDataTask, result: AnyObject?) -> Void in

				guard let response = result as? [String : AnyObject] else {
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"]))//change this later
					return
				}
				
				guard let certificatePEM = response["certificate"] as? String else {
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response: certificate"]))//change this later
					return
				}
				
				guard let customerId = response["customerId"] as? Int else {
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response: customer identifier"]))//change this later
					return
				}
				
				guard let patientId = response["PatientId"] as? String else {
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response: patient identifier"]))//change this later
					return
				}
				
				/*
				Data is valid, activation is successful. Retrieve optional device identifier and call success handler
				*/
				var deviceId: NSUUID?
				if let identifier = response["id"] as? String {
					deviceId = NSUUID(UUIDString: identifier)
				}
				
				success(certificatePEM: certificatePEM, customerId: customerId, patientId: patientId, deviceId: deviceId)
			},
			
			failure: {
				
				(task: NSURLSessionDataTask?, error: NSError) -> Void in

				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
						print(string)
					}
				}
				
				failure(error: error)
			}
		)
	}
	
	private func retrieveServiceURLsForRootURL(rootURL: NSURL?, withCompletion completion: (serviceURLs: HTTPServiceURLs) -> Void) -> Void {

		guard let host = rootURL?.host else {

			let empty = HTTPServiceURLs()
			completion(serviceURLs: empty)
			return
		}

		dns.fetchTXTRecordsForHost(host) {

			(records: [String : String]) -> Void in
			
			var urls = HTTPServiceURLs()
			
			if let path = records[self.deviceServicePathKey] {
				urls.device = NSURL(string: path)
			}
			if let path = records[self.patientServicePathKey] {
				urls.patient = NSURL(string: path)
			}
			if let path = records[self.vitalsServicePathKey] {
				urls.vitals = NSURL(string: path)
			}
			if let path = records[self.healthLibraryServicePathKey] {
				urls.healthLibrary = NSURL(string: path)
			}
			if let path = records[self.tokenServicePathKey] {
				urls.token = NSURL(string: path)
			}
			
			completion(serviceURLs: urls)
		}
	}

	private var httpClient: HTTPClient {

		return HTTPClient.sharedHTTPClient
	}
	
	private let dns = CIDNSResolver()

	private let deviceServicePathKey = "device"
	private let patientServicePathKey = "patient"
	private let vitalsServicePathKey = "vitals"
	private let healthLibraryServicePathKey = "healthlibrary"
	private let tokenServicePathKey = "token"
}
