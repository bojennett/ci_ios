//
//  CIPatient.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation
import CoreData


class CIPatient: NSManagedObject {

	override func awakeFromInsert() {
		
		super.awakeFromInsert()
		
		setPrimitiveValue("", forKey: "firstName")
		setPrimitiveValue("", forKey: "identifier")
		setPrimitiveValue(NSDate(), forKey: "dateOfBirth")
	}

}
