//
//  CalendarEvent+Persistence.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension CalendarEvent {
	
	init(persistentEvent: CICalendarEvent) {
		
		/*
		let identifier: String
		let name: String?
		
		let scheduleDate: NSDate?//theoretically, this may be nil in case recurrence rules are present
		let scheduleTimeZone: String
		
		let expirationMinutes: Int?
		
		let recurrenceRules: [RecurrenceRule]
		
		let occurrences: [CalendarEventOccurrence]
		*/
		
		identifier = persistentEvent.identifier!
		name = persistentEvent.name
		scheduleDate = persistentEvent.scheduleDate
		scheduleTimeZone = persistentEvent.scheduleTimeZone!
		expirationMinutes = persistentEvent.expirationMinutes?.integerValue
		
		recurrenceRules = (persistentEvent.recurrenceRules!.allObjects as! [CIRecurrenceRule]).map {RecurrenceRule(persistentRecurrenceRule: $0)}
		
		let persistentOccurrences = persistentEvent.occurrences
		occurrences = (persistentOccurrences!.allObjects as! [CICalendarEventOccurrence]).map {CalendarEventOccurrence(persistentOccurrence: $0)}
	}
	
	func setupPersistentCalendarEvent(event: CICalendarEvent) -> Void {

		event.scheduleDate = scheduleDate
		
		event.expirationMinutes = expirationMinutes
		event.name = name
		event.scheduleTimeZone = scheduleTimeZone
	}
}
