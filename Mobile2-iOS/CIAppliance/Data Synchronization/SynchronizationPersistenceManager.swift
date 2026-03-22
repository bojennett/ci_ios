//
//  SynchronizationPersistenceManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/25/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class SynchronizationPersistenceManager: NSObject {

	func savePatient(patient: Patient, inout changed: Bool) {
		
		patient.save(&changed)
	}
}
