//
//  RecurrenceRule+Network.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension RecurrenceRule {
	
	init?(networkResponse response: [String: AnyObject]) {
		
		guard let startDateString = response["StartDateUtc"] as? String,
			let frequencyString = response["Frequency"] as? String,
			let anInterval = response["Interval"] as? Int where anInterval > 0 else {
				return nil
		}
		
		guard let aStartDate = NSDate.dateFromUtc(startDateString),
			let aFrequency = Frequency(networkParameter: frequencyString) else {
			return nil
		}
		
		var anEndDate: NSDate?
		if let endDateString = response["EndDateUtc"] as? String {
			anEndDate = NSDate.dateFromUtc(endDateString)
		}

		/*
		To be refactored
		*/
		let cal = NSCalendar.currentCalendar()
		let weekdaySymbols = cal.standaloneWeekdaySymbols
		var aWeekdays: [Int]!
		if let textWeekdays = response["WeekDays"] as? [String] {
			
			aWeekdays = textWeekdays.flatMap {
				
				guard let index = weekdaySymbols.indexOf($0) else {
					return nil
				}
				
				return index + 1
			}
		}
		else {
			aWeekdays = []
		}
		
		var aMonthdays: [Int]! = response["MonthDays"] as? [Int]
		if aMonthdays == nil {
			aMonthdays = []
		}

		self.init(startDate: aStartDate, endDate: anEndDate, frequency: aFrequency, interval: anInterval, weekdays: aWeekdays, monthdays: aMonthdays)
	}
}

extension RecurrenceRule.Frequency {
	
	private init?(networkParameter: String) {
		
		switch networkParameter {
			
		case "Daily":
			self = .Daily
		case "Weekly":
			self = .Weekly
		case "Monthly":
			self = .Monthly
		default:
			return nil
		}
	}
}
