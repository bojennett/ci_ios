//
//  CalendarEvent.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

struct CalendarEvent {

	let identifier: String
	let name: String?
	
	let scheduleDate: NSDate?//theoretically, this may be nil in case recurrence rules are present
	let scheduleTimeZone: String
	
	let expirationMinutes: Int?

	let recurrenceRules: [RecurrenceRule]
	
	let occurrences: [CalendarEventOccurrence]
	
//	init(identifier anIdentifier: String, name aName: String?, scheduleDate aScheduleDate: NSDate?, scheduleTimeZone aScheduleTimeZone: String, expirationMinutes anExpirationMinutes: Int?, recurrenceRules aRecurrenceRules: [RecurrenceRule], occurrences anOccurrences: [CalendarEventOccurrence]) {
//		
//		identifier = anIdentifier
//		name = aName
//		
//		scheduleDate = aScheduleDate
//		scheduleTimeZone = aScheduleTimeZone
//		
//		expirationMinutes = anExpirationMinutes
//		
//		recurrenceRules = aRecurrenceRules
//		
//		occurrences = anOccurrences
//	}
}


extension CalendarEvent {
	
	init(event: CalendarEvent, occurrences newOccurrences: [CalendarEventOccurrence]) {
		
		identifier = event.identifier
		name = event.name
		scheduleDate = event.scheduleDate
		scheduleTimeZone = event.scheduleTimeZone
		expirationMinutes = event.expirationMinutes
		recurrenceRules = event.recurrenceRules
		
		occurrences = newOccurrences
	}
}
