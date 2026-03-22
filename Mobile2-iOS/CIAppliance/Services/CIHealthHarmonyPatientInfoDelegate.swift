//
//  CIHealthHarmonyPatientInfoDelegate.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 2/4/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

@objc
class CIHealthHarmonyPatientInfoDelegate: NSObject, CIHealthSessionPatientInfoDelegate {

	/**
	Singleton
	*/
	static let sharedDelegate: CIHealthHarmonyPatientInfoDelegate = {
		
		let client = CIHealthHarmonyPatientInfoDelegate()
		return client
	}()

	var	patientId: String? {
		get {
			guard let (_, patientId, _) = keychain.retrieveActivationIdentifiers() else {
				return nil
			}

			return patientId
		}
	}
	
	var customerId: Int {
		get {
			guard let (customerId, _, _) = keychain.retrieveActivationIdentifiers() else {
				return 0
			}
			
			return customerId
		}
	}
	
	private let keychain = Keychain()

}