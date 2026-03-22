//
//  CalendarEventOccurrence+Persistence.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/24/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation


extension CalendarEventOccurrence {
	
	init(persistentOccurrence: CICalendarEventOccurrence) {
		
		identifier = persistentOccurrence.identifier!

		status = Status(rawValue: persistentOccurrence.status!.integerValue)!
		scheduleDate = persistentOccurrence.scheduleDate!
		scheduleTimeZone = persistentOccurrence.scheduleTimeZone!
		expirationDate = persistentOccurrence.expirationDate
		
		name = persistentOccurrence.name
	}
	
	func setupPersistentOccurrence(persistentOccurrence: CICalendarEventOccurrence) {
		
		persistentOccurrence.identifier = identifier
		persistentOccurrence.status = status.rawValue

		persistentOccurrence.scheduleDate = scheduleDate
		persistentOccurrence.scheduleTimeZone = scheduleTimeZone
		persistentOccurrence.expirationDate = expirationDate
		
		persistentOccurrence.name = name
	}
}
