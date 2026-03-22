//
//  CIMaestroPatient.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 11/13/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation

class CIMaestroPatient: Codable {
	
	var patientID				: String
	var hhDeviceID				: String
	
	var customerNumber			: Int
	var deploymentNumber		: Int
	
	var healthLibraryURL		: String
	var patientServiceURL		: String
	var deviceServiceURL		: String
	var contentURL				: String
	var vitalsServiceURL		: String
	var aboutURL				: String
	var messagingHubURL			: String

	
	init() {
		patientID				= ""
		hhDeviceID				= ""
		
		customerNumber			= -1
		deploymentNumber		= -1
		
		healthLibraryURL		= ""
		patientServiceURL		= ""
		deviceServiceURL		= ""
		contentURL				= ""
		vitalsServiceURL		= ""
		aboutURL				= ""
		messagingHubURL			= ""
	}
	
	convenience init (_ dict: [String : Any ]) {
		self.init()
				
		if let test = dict["patientId"] as? String			{ self.patientID			= test }
		if let test = dict["hhDeviceId"] as? String			{ self.hhDeviceID			= test }
		
		if let test = dict["customerNumber"] as? Int		{ self.customerNumber		= test }
		if let test = dict["deploymentNumber"] as? Int		{ self.deploymentNumber		= test }
		
		if let test = dict["healthLibraryUrl"] as? String	{ self.healthLibraryURL		= test }
		if let test = dict["deviceServiceUrl"] as? String	{ self.deviceServiceURL		= test }
		if let test = dict["contentUrl"] as? String			{ self.contentURL			= test }
		if let test = dict["vitalsServiceUrl"] as? String	{ self.vitalsServiceURL		= test }
		if let test = dict["aboutUrl"] as? String			{ self.aboutURL				= test }
		if let test = dict["messagingHubUrl"] as? String	{ self.messagingHubURL		= test }
	}
	
	func json() -> String? {
		let jsonEncoder = JSONEncoder()
        do {
            let jsonData = try jsonEncoder.encode(self)
            return String(data: jsonData, encoding: .utf8)
        }
		catch {
            return nil
        }
	}
}

