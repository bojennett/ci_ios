//
//  ConfigurationInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class ConfigurationInteractor: NSObject {
    
    func updateThresholdsForUser(handler: (success: Bool, error :NSError?) -> Void) -> Void {
        
		if let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() {
			
            self.networkManager.requestVitalThresholdWithCustomerId(customerId, patientId: patientId, success: { (thresholdDict) -> Void in
                
                self.coreDataManager.saveAndUpdateThresholdsWithData(thresholdDict, complete: { (success, error) -> Void in
                    
                    handler(success: success, error: error)
                    
                })
                
                }) { (error) -> Void in
                    
                    handler(success: false, error: error)
                    
            }
        }
		else {
            
            let error = NSError(domain: "", code: 0, userInfo: ["reason" : "No Customer or Patient ID"])//TODO: change this later
            handler(success: false, error: error)
        }
    }

	func retrievePatient(handler: (success: Bool, patient: Patient?) -> Void) -> Void {
		
		if let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() {
			
            networkManager.requestPatientWithCustomerId(customerId, patientId: patientId, handler: handler)
            
        }
		else {
            
//            let error = NSError(domain: "", code: 0, userInfo: ["reason" : "No Customer or Patient ID"])//TODO: change this later
            handler(success: false, patient: nil)
        }
	}
	
	private let networkManager = ConfigurationNetworkManager()
    private let coreDataManager = ConfigurationCoreDataManager()
	private let keychain = Keychain()
}
