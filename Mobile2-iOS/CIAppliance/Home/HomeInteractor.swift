//
//  HomeInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class HomeInteractor: NSObject {

	func addCaringNote(caringNote: String) {
		
		persistenceManager.addCaringNote(caringNote)
	}

	func retrieveCurrentCaringNote() -> String? {
		
		return persistenceManager.retrieveCurrentCaringNote()
	}

	func dismissCurrentCaringNote() -> String? {
		
		return persistenceManager.dismissCurrentCaringNote()
	}

	func retrievePatient(completion: (patient: Patient?) -> Void) -> Void {
		
		guard let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() else {
		
			/*
			There is no activation, no networking is possible. Return a cached patient
			*/
			let patient = self.persistenceManager.retrievePatient()
			completion(patient: patient)
			return
		}
		
		networkManager.requestPatientWithCustomerId(customerId, patientId: patientId, handler: {
			
			(success: Bool, patient: Patient?) in
			
			var resultingPatient: Patient?
			
			if let patient = patient where success {
			
				/*
				Persist the new Patient's data
				*/
				self.persistenceManager.storePatient(patient)
				resultingPatient = patient
			}
			else {
				
				/*
				Network call has failed. Use a local-stored value
				*/
				resultingPatient = self.persistenceManager.retrievePatient()
			}
			
			/*
			Finalize the procedure
			*/
			completion(patient: resultingPatient)
		})
	}
	
	private let networkManager = HomeNetworkManager()
	private let persistenceManager = HomePersistenceManager()
	private let keychain = Keychain()
}
