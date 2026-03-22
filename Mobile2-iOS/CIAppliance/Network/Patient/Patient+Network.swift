//
//  Patient+Network.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension Patient {
	
	convenience init?(networkResponse response: [String : AnyObject], dateOfBirthFormatter dateFormatter: NSDateFormatter) {

		guard let identifier = response["Id"] as? String else {
			return nil
		}

		guard let firstName = response["FirstName"] as? String else {
			return nil
		}
		
		guard let dateOfBirthPlain = response["BirthDate"] as? String else {
			return nil
		}
		
		guard let dateOfBirth = dateFormatter.dateFromString(dateOfBirthPlain) else {
			return nil
		}
		
		guard let genderPlain = response["Gender"] as? String else {
			return nil
		}
		
		guard let gender = Patient.Gender(networkParameter: genderPlain) else {
			return nil
		}
		
		guard let statusPlain = response["Status"] as? String else {
			return nil
		}
		
		guard let status = Patient.Status(networkParameter: statusPlain) else {
			return nil
		}
		
		self.init(identifier: identifier, firstName: firstName, dateOfBirth: dateOfBirth, gender: gender, status: status)
	}
}

extension Patient.Gender {
	
	private init?(networkParameter: String) {
		
		switch networkParameter {
		
		case "Male":
			self = .Male
		case "Female":
			self = .Female
        case "Other":
            self = .Other
        case "Unknown":
            self = .Unknown
		default:
			return nil
		}
	}
}

extension Patient.Status {
	
	private init?(networkParameter: String) {
		
		switch networkParameter {

		case "Inactive":
			self = .Inactive
		case "InTraining":
			self = .Training
		case "Active":
			self = .Active
		default:
			return nil
		}
	}
}
