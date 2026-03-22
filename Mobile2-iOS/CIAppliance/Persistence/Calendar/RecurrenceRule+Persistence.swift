//
//  RecurrenceRule+Persistence.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/15/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension RecurrenceRule {
	
	init(persistentRecurrenceRule: CIRecurrenceRule) {
		
		startDate = persistentRecurrenceRule.startDate!
		endDate = persistentRecurrenceRule.endDate
		interval = persistentRecurrenceRule.interval!.integerValue
		
		let frequencyRaw = persistentRecurrenceRule.frequency!.integerValue
		frequency = Frequency(rawValue: frequencyRaw)!
		
		let flattenWeekdays = persistentRecurrenceRule.weekdays!.unsignedShortValue
		let maxWeekdaysCount = sizeofValue(flattenWeekdays) * 8
		weekdays = [Int](count: maxWeekdaysCount, repeatedValue: 0).enumerate().flatMap {
			
			let zeroBasedWeekday = UInt16($0.0)
			let weekdayMask: UInt16 = 0b1 << zeroBasedWeekday
			let hasDay = (flattenWeekdays & weekdayMask) != 0
			return hasDay ? Int(zeroBasedWeekday + 1) : nil
		}

		let flattenMonthdays = persistentRecurrenceRule.monthdays!.unsignedIntValue
		let maxMonthdaysCount = sizeofValue(flattenMonthdays) * 8
		monthdays = [Int](count: maxMonthdaysCount, repeatedValue: 0).enumerate().flatMap {
			
			let zeroBasedMonthday = UInt32($0.0)
			let monthdayMask: UInt32 = 0b1 << zeroBasedMonthday
			let hasDay = (flattenMonthdays & monthdayMask) != 0
			return hasDay ? Int(zeroBasedMonthday + 1) : nil
		}
	}
	
	func setupPersistentRecurrenceRule(recurrenceRule: CIRecurrenceRule) {
		
		recurrenceRule.startDate = startDate
		recurrenceRule.endDate = endDate
		recurrenceRule.frequency = frequency.rawValue
		recurrenceRule.interval = interval

		var flattenWeekdays: UInt16 = 0
		weekdays.forEach { (weekday: Int) in
			
			let zeroBasedWeekday = UInt16(weekday - 1)
			let weekdayMask: UInt16 = 0b1 << zeroBasedWeekday
			flattenWeekdays |= weekdayMask
		}
		recurrenceRule.weekdays = NSNumber(unsignedShort: flattenWeekdays)
		
		var flattenMonthdays: UInt32 = 0
		monthdays.forEach { (monthday: Int) in
			
			let zeroBasedMonthday = UInt32(monthday - 1)
			let monthdayMask: UInt32 = 0b1 << zeroBasedMonthday
			flattenMonthdays |= monthdayMask
		}
		recurrenceRule.monthdays = NSNumber(unsignedInt: flattenMonthdays)
	}
}
