//
//  CalendarEvent+Network.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension CalendarEvent {
	
	init?(networkResponse response: [String : AnyObject]) {
		
		guard let anIdentifier = response["Id"] as? String else {
			return nil
		}
		identifier = anIdentifier
		
		guard let aScheduleTimeZone = response["EventTz"] as? String else {
			return nil
		}
		scheduleTimeZone = aScheduleTimeZone

		expirationMinutes = response["ExpireMinutes"] as? Int
		name = response["Name"] as? String
		
		/*
		Recurrence rules
		*/
		var aRecurrenceRules: [RecurrenceRule] = []
		
		if let recurrenceRulesData = response["RecurrenceRules"] as? [[String: AnyObject]] {
			
			for recurrenceRuleData in recurrenceRulesData {
				
				if let recurrenceRule = RecurrenceRule(networkResponse: recurrenceRuleData) {

					aRecurrenceRules.append(recurrenceRule)
				}
			}
		}
		
		recurrenceRules = aRecurrenceRules
		
		/*
		Common schedule date. Must be non-nil in case there're no recurrence rules
		*/
		var aScheduleDateOrNil: NSDate?
		if let scheduleDateString = response["DueUtc"] as? String {
			guard let aScheduleDate = NSDate.dateFromUtc(scheduleDateString) else {
				return nil
			}
			aScheduleDateOrNil = aScheduleDate
		}
		
		guard !(aRecurrenceRules.count == 0 && aScheduleDateOrNil == nil) else {
			return nil
		}

		scheduleDate = aScheduleDateOrNil
		
		occurrences = []
	}
}
