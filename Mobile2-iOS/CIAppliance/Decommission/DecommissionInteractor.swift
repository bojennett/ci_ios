//
//  DecommissionInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation


class DecommissionInteractor: NSObject {
	
	func decommission(completion: (success: Bool, error: NSError?) -> Void) {

		/*
		Retrieve IDs
		*/
		guard let (customerId, _, deviceId) = keychain.retrieveActivationIdentifiers() else {
			
			completion(success: true, error: nil)
			return
		}
		
		/*
		Acknowledge decommission
		*/
		networkManager.asknoledgeDecommissionWithCustomerId(customerId, deviceId: deviceId) {
			
			(success, error) in
			
			/*
			Decommission is acknowledged, start decommission
			*/
			self.networkManager.startDecommissionWithCustomerId(customerId, deviceId: deviceId) {
				
				(success: Bool, error: NSError?) in
				
				/*
				Decommission process is started. Remove all the persistent data
				*/
				self.persistenceManager.cleanup {
					
					(success, error) in
					
					/*
					Persistent data is cleared up. Complete decommission
					*/
					self.networkManager.completeDecommissionWithCustomerId(customerId, deviceId: deviceId) {
						
						(success: Bool, error: NSError?) in
						
						/*
						Decommission is completed. No API calls are possible at this moment.
						Cleanup the Keychain
						*/
						self.keychain.cleanup()
						
						/*
						Cleanup user defaults
						*/
						self.cleanupUserDefaults()
						
						/*
						Setup default values for some user defaults
						*/
						CISettings.initSettings()
						
						/*
						Finalize decommission
						*/
						completion(success: success, error: error)
					}
				}
			}
		}
	}
	
	private func cleanupUserDefaults() {
	
		let userDefaults = NSUserDefaults.standardUserDefaults()
		let userDefaultsDictionary = userDefaults.dictionaryRepresentation()
		let userDefaultKeys = userDefaultsDictionary.keys
		
		for userDefaultKey in userDefaultKeys {
			
			if userDefaultKey.containsString("careinnovations") {//TODO: to be refactored
				userDefaults.removeObjectForKey(userDefaultKey)
			}
		}
	}
	
	private let persistenceManager = DecommissionPersistenceManager()
	private let networkManager = DecommissionNetworkManager()
	private let keychain = Keychain()
}
