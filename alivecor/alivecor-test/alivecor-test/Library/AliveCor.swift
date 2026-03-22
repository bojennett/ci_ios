//
//  AliveCor.swift
//  alivecor-test
//
//  Created by Joseph A. Bennett on 5/5/21.
//

import Foundation
import AliveCorKitLite

class AliveCor {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	var authorizeSuccess:(()->())?
	var authorizeFailure:((_ error: String)->())?
	
	var measurementSuccess:((_ result: String)->())?
	var measurementFailure:(()->())?
	
	internal var aliveCorKitController: ACViewController?
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		aliveCorKitController = ACViewController()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func authorize(bundleID: String, partnerID: String, teamID: String) {

		var parameters = [ String : String]()
		parameters["bundleId"]		= bundleID
		parameters["partnerId"]		= partnerID
		parameters["patientMrn"]	= "Alex"
		parameters["teamId"]		= teamID
		
		let jsonData = try? JSONSerialization.data(withJSONObject: parameters)

		let url = URL(string: "https://sdk-auth-partner-staging.herokuapp.com/token")!
		var request = URLRequest(url: url)
		request.httpMethod = "POST"
		
		request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
		request.httpBody = jsonData

		let task = URLSession.shared.dataTask(with: request){ data, response, error in
			DispatchQueue.main.async {
				if let error = error {
					//print("Data Task Error -> \(error.localizedDescription)")
					self.authorizeFailure?("Session error: \(error.localizedDescription)")
					return
				}

				do {
					if let response = response as? HTTPURLResponse {
						if (response.statusCode != 200) {
							self.authorizeFailure?("Bad HTTP Response: \(response.statusCode)")
							return
						}
						
						//print ("The response: \(response)")
						let result = try JSONSerialization.jsonObject(with: data!, options: []) as? [String : Any]

						if let result = result {
							//print ("The Result is -> \(result)")
							
							if let jwt = result["jwt"] as? String {
								ACKManager.initWithApiKey(jwt, isDebugMode: true) { (error, ackConfiguration) in
									//print ("version: \(ACKManager.sharedInstance().version)")
									//print ("configuration: \(ACKManager.sharedInstance().configuration.expirationDate)")

									if let error = error {
										//print ("ACKManager: error = \(error.localizedDescription)")
										self.authorizeFailure?("Ack error: \(error.localizedDescription)")
									}
									else {
										//print ("ACKManager worked!")
										self.authorizeSuccess?()
									}

								}
							}
							else {
								self.authorizeFailure?("Did not receive a JWT response")
							}
							
						}
						else {
							self.authorizeFailure?("Did not receive a result to parse")
						}
					}
					else {
						self.authorizeFailure?("No response")
					}
				}
				catch {
					self.authorizeFailure?("Result error: \(error)")
				}
			}
		}

		task.resume()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure() {
		ACKManager.sharedInstance().checkStatus { (error, configuration) in
			if let error = error {
				print ("Did not work: \(error.localizedDescription)")
			}
			else {
				self.presentEcgRecordingController()
			}
		}
	}
	
	func presentEcgRecordingController() {
		//Settings *settings = [Settings sharedInstance];
		
		let deviceType	= ACKDeviceType.triangle
		let leadsConfig = ACKLeadsConfig.single
		let duration	= 30
		let filterType	= ACKFilterType.original
				
		if let controller = aliveCorKitController {
			
			controller.done		= { measurement in
				print ("DONE: \(measurement)")
				self.measurementSuccess?(measurement)
			}
			
			controller.canceled	= {
				print ("CANCELED")
			}
			
			controller.failed	= {
				print ("FAILED")
			}
			
			let window = UIApplication.shared.connectedScenes
					.filter({$0.activationState == .foregroundActive})
					.map({$0 as? UIWindowScene})
					.compactMap({$0})
					.first?.windows
					.filter({$0.isKeyWindow}).first
			
			if (window != nil) {
				let rootViewController = window!.rootViewController

				if (rootViewController != nil) {
					controller.start(deviceType: deviceType, leadsConfig: leadsConfig, filterType: filterType, maxDuration: duration, viewController: rootViewController!)
				}
				else {
					print ("no root controller")
				}
			}
			else {
				print ("no window")
			}
		}
	}
}
