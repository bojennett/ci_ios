//
//  Patient.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class Patient: NSObject {

	init(identifier: String, firstName: String, dateOfBirth: NSDate, gender: Gender, status: Status) {
		
		self.identifier = identifier
		self.firstName = firstName
		self.dateOfBirth = dateOfBirth
		self.gender = gender
		self.status = status
		
		super.init()
	}
	
	let identifier: String
	let firstName: String
	let dateOfBirth: NSDate
	let gender: Gender
	let status: Status
	
	@objc enum Gender : UInt16 {
		case Male
		case Female
        case Other
        case Unknown
	}
	
	@objc enum Status : UInt16 {
		case Inactive
		case Training
		case Active
	}
}
