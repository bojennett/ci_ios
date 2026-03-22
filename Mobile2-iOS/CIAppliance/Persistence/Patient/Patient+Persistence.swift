//
//  Patient+Persistence.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension Patient {

	convenience init?(patientDB: CIPatient) {

//		guard let identifier = patientDB.identifier, let firstName = patientDB.firstName, let dateOfBirth = patientDB.dateOfBirth, let genderDB = patientDB.gender, let statusDB = patientDB.status else {
//			
//			return nil
//		}
		
		guard let gender = Gender(rawValue: patientDB.gender.unsignedShortValue), let status = Status(rawValue: patientDB.status.unsignedShortValue) else {
			return nil
		}
		
		self.init(identifier: patientDB.identifier, firstName: patientDB.firstName, dateOfBirth: patientDB.dateOfBirth, gender: gender, status: status)
	}
	
	func save(inout changed: Bool) {
		
		MagicalRecord.saveWithBlockAndWait {
			
			(context: NSManagedObjectContext!) -> Void in
			
			let connectionInfo = CIConnectionInfo.MR_findFirstInContext(context) ?? CIConnectionInfo.MR_createEntityInContext(context)!

			var patientDB: CIPatient! = connectionInfo.patient
			if patientDB == nil {
			
				patientDB = CIPatient.MR_createEntityInContext(context)
				connectionInfo.patient = patientDB
			}
			
			changed = self.setupPatientManagedObject(patientDB)
		}
	}
	
	func setupPatientManagedObject(patientDB: CIPatient) -> Bool {

		var changed = false
		
		if patientDB.identifier != identifier {

			patientDB.identifier = identifier
			changed = true
		}
		
		if patientDB.firstName != firstName {
			
			patientDB.firstName = firstName
			changed = true
		}
		
		if !patientDB.dateOfBirth.isEqualToDate(dateOfBirth) {
			
			patientDB.dateOfBirth = dateOfBirth
			changed = true
		}
		
		let genderDB = NSNumber(unsignedShort: gender.rawValue)
		if !patientDB.gender.isEqualToNumber(genderDB) {

			patientDB.gender = genderDB
			changed = true
		}

		let statusDB = NSNumber(unsignedShort: status.rawValue)
		if !patientDB.status.isEqualToNumber(statusDB) {
			
			patientDB.status = statusDB
			changed = true
		}
		
		return changed
	}
}
