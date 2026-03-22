//
//  MeasurementValue.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class MeasurementValue: NSObject {

	init(type typeValue: NSNumber, value valueValue: NSNumber, unit unitValue: String) {
		
		type = typeValue
		value = valueValue
		unit = unitValue
		
		super.init()
	}
	
	let type: NSNumber
	let value: NSNumber
	let unit: String
}
