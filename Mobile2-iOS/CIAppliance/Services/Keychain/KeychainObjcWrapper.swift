//
//  KeychainObjcWrapper.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/27/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class KeychainObjcWrapper: Keychain {

	func retrieveActivationIdentifiersPayload() -> KeychainObjcWrapperPayload? {

		guard let (customerId, patientId, deviceId) = retrieveActivationIdentifiers() else {
			return nil
		}

		return KeychainObjcWrapperPayload(customerId: customerId, patientId: patientId, deviceId: deviceId)
	}
}

class KeychainObjcWrapperPayload : NSObject {
	
	private init(customerId: Int, patientId: String, deviceId: String) {

		self.customerId = NSNumber(integer: customerId)
		self.patientId = patientId
		self.deviceId = deviceId
		
		super.init()
	}

	let customerId: NSNumber
	let patientId: String
	let deviceId: String
}
