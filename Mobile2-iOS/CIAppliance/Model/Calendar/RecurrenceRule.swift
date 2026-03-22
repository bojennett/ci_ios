//
//  RecurrenceRule.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

struct RecurrenceRule {
	
	let startDate: NSDate
	let endDate: NSDate?
	let frequency: Frequency
	let interval: Int///always positive
	let weekdays: [Int]///weekdays are 1-based to fit corresponding iOS NSCalendar units
	let monthdays: [Int]///monthdays are 1-based to fit corresponding iOS NSCalendar units
	
	enum Frequency: Int {
		
		case Daily
		case Weekly
		case Monthly
	}
}
