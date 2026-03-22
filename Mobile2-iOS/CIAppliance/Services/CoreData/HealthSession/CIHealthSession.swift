//
//  CIHealthSession.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/5/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation
import CoreData


class CIHealthSession: NSManagedObject {

	@NSManaged var sessionElements: NSMutableOrderedSet?

	/**
	* Instantiate the instance using the passed calendar item and protocol to set the properties values
	*/
	convenience init(withOccurrence occurrence: CICalendarEventOccurrence, targetProtocol: CIHealthSessionProtocol, inContext context: NSManagedObjectContext){
		
		let entity = NSEntityDescription.entityForName("CIHealthSession", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		calendarItem = occurrence

		sessionElements = NSMutableOrderedSet()
		isPrivate = targetProtocol.isPrivate
		relatedProtocol = targetProtocol
	}
    
    /*
     Initialize the default health session
     */
    
    convenience init(targetProtocol: CIHealthSessionProtocol, inContext context: NSManagedObjectContext){
        
        let entity = NSEntityDescription.entityForName("CIHealthSession", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)

        
        sessionElements = NSMutableOrderedSet()
        isPrivate = targetProtocol.isPrivate
        relatedProtocol = targetProtocol
    }
    

	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> NSDictionary {
		let dictionary = NSMutableDictionary()
		
		if identifier != nil{
			dictionary["Id"] = identifier
		}
		if startDate != nil{
			dictionary["StartedUtc"] = startDate!.toUtcString()
		}
		if let timeZone = startTimeZone {
			dictionary["StartedTz"] = timeZone
		}
		if let scheduleDate = calendarItem?.scheduleDate {
			dictionary["ScheduledUtc"] = scheduleDate.toUtcString()
		}
		if let timeZone = calendarItem?.scheduleTimeZone {
			dictionary["ScheduledTz"] = timeZone
		}
		if let completionDate = completionDate {
			
			dictionary["CompletedUtc"] = completionDate.toUtcString()
			dictionary["IsIncomplete"] = false
		}
		else {
			dictionary["CompletedUtc"] = NSDate().toUtcString() // default to now for posting
			dictionary["IsIncomplete"] = true
		}
		if let timeZone = completionTimeZone {
			dictionary["CompletedTz"] = timeZone
		}
		else {
			dictionary["CompletedTz"] = NSTimeZone.localTimeZone().name
		}
		if let protocolIdentifier = relatedProtocol?.identifier {
			dictionary["ProtocolId"] = protocolIdentifier
		}
		if let protocolName = relatedProtocol?.name?.text {
			dictionary["ProtocolName"] = protocolName
		}
		if isPrivate != nil{
			dictionary["IsPrivate"] = isPrivate!.boolValue
		}
		if let calendarItemIdentifier = calendarItem?.event?.identifier {
			dictionary["CalendarItemId"] = calendarItemIdentifier
		}

		dictionary["ProcessingType"] = "Production"
		
		if let sessionElements = sessionElements {
			
			var dictionaryElements = [NSDictionary]()
			
            for element in sessionElements {
				if let element = element as? CIHealthSessionElement {
					/*
					Don't post information on skipped questions, such as autofilled steps measurements.
					*/
					if element.answeredDate != nil {
						dictionaryElements.append(element.toDictionary())
					}
				}
			}
			dictionary["Elements"] = dictionaryElements
		}

		return dictionary
	}
	
	func availableNow() -> Bool {

		return calendarItem?.scheduleDate?.compare(NSDate()) == .OrderedAscending
			&& calendarItem?.expirationDate?.compare(NSDate()) != .OrderedAscending
	}
	
	func isFirst() -> Bool {

		if let calendarItem = calendarItem?.MR_inThreadContext(),
			let items = calendarItem.healthSessions?.array,
			let firstItem = items.first as? CIHealthSession {

			return firstItem.relatedProtocol?.identifier == self.relatedProtocol?.identifier
		} else {

			return false
		}
	}
	
	func isLast() -> Bool {
		
		if let calendarItem = calendarItem?.MR_inThreadContext(),
			let items = calendarItem.healthSessions?.array,
			let lastItem = items.last as? CIHealthSession {
			
			return lastItem.relatedProtocol?.identifier == self.relatedProtocol?.identifier
		} else {

			return false
		}
	}
}
