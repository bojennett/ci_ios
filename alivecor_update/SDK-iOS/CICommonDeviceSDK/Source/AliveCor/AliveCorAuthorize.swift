//
//  AliveCorAuthorize.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/6/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import AliveCorKitLite

class AliveCorAuthorize {
	
	var failure			: ((_ error: String)->())?
	var success			: (()->())?
	
	internal var _isAuthorized	= false
	
	var isAuthorized	: Bool {
		return (_isAuthorized)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func go(url: String, bundleID: String, partnerID: String, teamID: String, isDebug: Bool) {
		var haveCalledAckManager	= false

		var parameters = [ String : String]()
		parameters["bundleId"]		= bundleID
		parameters["partnerId"]		= partnerID
		parameters["patientMrn"]	= "Patient"
		parameters["teamId"]		= teamID
		
		let jsonData = try? JSONSerialization.data(withJSONObject: parameters)

		let url = URL(string: url)!
		var request = URLRequest(url: url)
		request.httpMethod = "POST"
		
		request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
		request.httpBody = jsonData

		let task = URLSession.shared.dataTask(with: request){ data, response, error in
			DispatchQueue.main.async {
				if let error = error {
					//print("Data Task Error -> \(error.localizedDescription)")
					self.failure?("Session error: \(error.localizedDescription)")
					return
				}

				do {
					if let response = response as? HTTPURLResponse {
						if (response.statusCode != 200) {
							self.failure?("Bad HTTP Response: \(response.statusCode)")
							return
						}
						
						//print ("The response: \(response)")
						let result = try JSONSerialization.jsonObject(with: data!, options: []) as? [String : Any]

						if let result = result {
							//print ("The Result is -> \(result)")
							
							if let jwt = result["jwt"] as? String {
								log?.v ("JWT result is good")
								ACKManager.initWithApiKey(jwt, isDebugMode: isDebug) { (error, ackConfiguration) in
									//print ("version: \(ACKManager.sharedInstance().version)")
									//print ("configuration: \(ACKManager.sharedInstance().configuration.expirationDate)")
									
									if (haveCalledAckManager == false) {
										if let error = error {
											//print ("ACKManager: error = \(error.localizedDescription)")
											log?.v ("ACKManager failed")
											self.failure?("Ack error: \(error.localizedDescription)")
										}
										else {
											log?.v ("ACKManager successful")
											self.success?()
										}
									}
									else {
										log?.w ("initWithApiKey fired again, but i've already signaled the rest of the logic.  Suppress...")
									}
									
									haveCalledAckManager	= true	// Ensure we only fire this once...
								}
							}
							else {
								self.failure?("Did not receive a JWT response")
							}
							
						}
						else {
							self.failure?("Did not receive a result to parse")
						}
					}
					else {
						self.failure?("No response")
					}
				}
				catch {
					self.failure?("Result error: \(error)")
				}
			}
		}

		task.resume()
	}

}
