//
//  HealthSessionPersistenceManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class HealthSessionPersistenceManager: NSObject {
	
	init(operationQueue anOperationQueue: NSOperationQueue) {
		
		operationQueue = anOperationQueue
		super.init()
	}
    
    /*
     Retrieve all the default health sessions for the patient
     */
    
    func retrieveDefaultSessions(completion:(Defaultevents:[DefaultHealthSession])->Void){
        
        let defaultSessions = {
        
            (context:NSManagedObjectContext) in
            
            let persistentEvents = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
            let events = persistentEvents.map {
                DefaultHealthSession(DefaultSession: $0)
            }
            
            /*
             Finalize
             */
            NSOperationQueue.mainQueue().addOperationWithBlock {
                completion(Defaultevents: events)
            }
        
        }
        /*
         Perform operation
         */
        let operation = CIPersistenceOperation(defaultSessions)
        operation.name = "retrieveAllDefalutSessions"
        operationQueue.addOperation(operation)

    }
    
    func fetchDefaultSession(completion:(defaultSessionEvents:[CIDefaultSession])->(Void)){
        
        let defaultSessions = {

            (context:NSManagedObjectContext) in
            
            let persistentEvents = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
            
            completion(defaultSessionEvents:persistentEvents)

        }
        
        /*
         Perform operation
         */
        let operation = CIPersistenceOperation(defaultSessions)
        operation.name = "retrieveAllDefalutSessions"
        operationQueue.addOperation(operation)

    }

	/**
	Retrieves all events from the system
	*/
	func retrieveAllEvents(completion: (events: [CalendarEvent])->Void) {
		
		/*
		Initialize the work
		*/
		let retrieve = {
			
			(context: NSManagedObjectContext) in
			
			let persistentEvents = CICalendarEvent.MR_findAllInContext(context) as! [CICalendarEvent]
			let events = persistentEvents.map {CalendarEvent(persistentEvent: $0)}
			
			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion(events: events)
			}
		}
		
		/*
		Perform operation
		*/
		let operation = CIPersistenceOperation(retrieve)
		operation.name = "retrieveAllCalendarEvents"
		operationQueue.addOperation(operation)
	}
	
	/**
	Retrieve all current and future occurrences that are executable
	*/
	func retrieveUpcomingOccurrencesWithCurrentDate(currentDate: NSDate, sortedByKey modelKey: String, completion: (occurrences: [CalendarEventOccurrence])->Void) {
		
		let retrieve = {
			
			(context: NSManagedObjectContext) in
			
			let query = "(ANY healthSessions.completionDate = NULL) AND " +
			"(expirationDate = NULL OR expirationDate > %@)"
			let predicate = NSPredicate(format: query, currentDate)
			
			let persistentKey = modelKey//currently we have one-to-one correspondence between all the properties, so just use it as it is...
			
			let persistentOccurrences = CICalendarEventOccurrence.MR_findAllSortedBy(persistentKey, ascending: true, withPredicate: predicate, inContext: context) as! [CICalendarEventOccurrence]
			
			let occurrences = persistentOccurrences.map {CalendarEventOccurrence(persistentOccurrence: $0)}
			/*
			Finalization
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion(occurrences: occurrences)
			}
		}
		
		/*
		Perform operation
		*/
		let operation = CIPersistenceOperation(retrieve)
		operation.name = "retrieveUpcomingCalendarEventsOccurrences"
		operationQueue.addOperation(operation)
	}

	/**
	Occurrences cleanup
	*/
	func deleteTransientNonPastAndSubmittedOrphanOccurrencesWithCurrentDate(currentDate: NSDate, completion: Void->Void) {
		
		let delete = {
			
			(context: NSManagedObjectContext) in
			
			/*
			Deletion predicate
			*/
			let transientStatus: NSNumber = CalendarEventOccurrence.Status.Transient.rawValue
			let transient = NSPredicate(format: "status = %@", transientStatus)
			let nonPast = NSPredicate(format: "expirationDate = NULL OR expirationDate > %@", currentDate)
			let transientNonPast = NSCompoundPredicate(andPredicateWithSubpredicates: [transient, nonPast])
			
			let submitted = NSPredicate(format: "SUBQUERY(healthSessions, $hs, $hs.submissionDate = NULL).@count = 0"/*"NONE healthSessions.submissionDate = NULL"*/)
			let orphan = NSPredicate(format: "event = NULL")
			let submittedOrphan = NSCompoundPredicate(andPredicateWithSubpredicates: [submitted, orphan])
			
			let predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [transientNonPast, submittedOrphan])
			
			/*
			Perform the deletion
			*/
			CICalendarEventOccurrence.MR_deleteAllMatchingPredicate(predicate, inContext: context)
			context.MR_saveToPersistentStoreAndWait()
			
			/*
			Finalization
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion()
			}
		}
		
		/*
		Perform operation
		*/
		let operation = CIPersistenceOperation(delete)
		operation.name = "deleteCalendarEventsOccurrences"
		operationQueue.addOperation(operation)
	}
    
    /*
    Add the default health session occurances and create a health session
    */
    func addDefaulthHealthSessionsOccurances(defaultsessionevents:[DefaultHealthSession],completion: Void->Void)
    {
        let queue = {
        
           (context: NSManagedObjectContext) in
            
            let predicate = NSPredicate(format: "identifier IN %@", defaultsessionevents.map{$0.defaultSessionId})
            let persistentEvents = CIDefaultSession.MR_findAllWithPredicate(predicate, inContext: context) as! [CIDefaultSession]
            
            if persistentEvents.count == 1 {
                
                defaultsessionevents.forEach{
                    
                    /*
                     Retrieve persistent event
                     */
                    let eventIdentifier = $0.defaultSessionId
                    let persistentEventIndexOrNil = persistentEvents.indexOf {$0.identifier == eventIdentifier}
                    guard let persistentEventIndex = persistentEventIndexOrNil else {
                        assertionFailure("event with identifier \(eventIdentifier) is not found")
                        abort()
                    }
                    let persistentEvent = persistentEvents[persistentEventIndex]
                    
                    self.createDefaultHealthSessionsForSessionEvent(DefaultSessionEvent: persistentEvent, inContext: context)
                    
                }
                
                /*
                 Save the changes
                 */
                context.MR_saveToPersistentStoreAndWait()

            }else{
                /*
                 Retrieve persistent event
                 */
                defaultsessionevents.forEach{
                    
                    /*
                     Retrieve persistent event
                     */
                    let eventIdentifier = $0.defaultSessionId
                    let persistentEventIndexOrNil = persistentEvents.indexOf {$0.identifier == eventIdentifier}
                    guard let persistentEventIndex = persistentEventIndexOrNil else {
                        assertionFailure("event with identifier \(eventIdentifier) is not found")
                        abort()
                    }
                    let persistentEvent = persistentEvents[persistentEventIndex]
                    self.UpdateDefaultHealthSessionsForSessionEvent(DefaultSessionEvent: persistentEvent, inContext: context)

                }
                
                /*
                 Save the changes
                 */
                context.MR_saveToPersistentStoreAndWait()
                

            }
            /*
             Finalize
             */
            NSOperationQueue.mainQueue().addOperationWithBlock {
                completion()
            }

        
        }
        
        /*
         Perform operation
         */
        let operation = CIPersistenceOperation(queue)
        operation.name = "addDefaultSessions"
        operationQueue.addOperation(operation)

    }

	/**
	Add occurrences from the specified events to the corresponding persistent events. All the persistent events must already exist. None of the specified occurrences must exsist
	*/
	func addOccurrencesForEvents(events: [CalendarEvent], completion: Void->Void) {
		
		let add = {
			
			(context: NSManagedObjectContext) in
			
			/*
			Fetch persistent events
			*/
			let predicate = NSPredicate(format: "identifier IN %@", events.map{$0.identifier})
			let persistentEvents = CICalendarEvent.MR_findAllWithPredicate(predicate, inContext: context) as! [CICalendarEvent]
			
			/*
			Flatten occurrences
			*/
			let occurrences = events.flatMap {

				(event: CalendarEvent) -> [(CalendarEventOccurrence, CalendarEvent)] in

				let pairedOccurrences = event.occurrences.map {($0, event)}
				return pairedOccurrences
			}
			
			/*
			Create persistent occurrences
			*/
			occurrences.forEach {
				
				/*
				Retrieve occurrence
				*/
				let occurrence = $0.0
				
				/*
				Retrieve persistent event
				*/
				let eventIdentifier = $0.1.identifier
				let persistentEventIndexOrNil = persistentEvents.indexOf {$0.identifier == eventIdentifier}
				guard let persistentEventIndex = persistentEventIndexOrNil else {
					assertionFailure("event with identifier \(eventIdentifier) is not found")
					abort()
				}
				let persistentEvent = persistentEvents[persistentEventIndex]
				
				/*
				Create a persistent occurrence
				*/
				let persistentOccurrence = CICalendarEventOccurrence.MR_createEntityInContext(context)
				occurrence.setupPersistentOccurrence(persistentOccurrence!)
				persistentOccurrence!.event = persistentEvent
				
				/*
				Create occurrence's health sessions with copying protocols
				*/
				self.createHealthSessionsForOccurrence(persistentOccurrence!, withEvent: persistentEvent, inContext: context)
			}
			
			/*
			Save the changes
			*/
			context.MR_saveToPersistentStoreAndWait()
			
			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion()
			}
		}
		
		/*
		Perform operation
		*/
		let operation = CIPersistenceOperation(add)
		operation.name = "addOccurrences"
		operationQueue.addOperation(operation)
	}
	
	private func createHealthSessionsForOccurrence(occurrence: CICalendarEventOccurrence, withEvent event: CICalendarEvent, inContext context: NSManagedObjectContext) {
		
		for eventProtocol in event.protocols!.array as! [CICalendarEventProtocol] {
			/*
			Create a health session protocol
			*/
			let modelProtocol = Protocol(persistentProtocol: eventProtocol)
			let sessionProtocol = CIHealthSessionProtocol.MR_createEntityInContext(context)
			modelProtocol.setupPersistentProtocol(sessionProtocol!, inContext: context)
			
			/*
			Create and setup a health session
			*/
			let _ = CIHealthSession(withOccurrence: occurrence, targetProtocol: sessionProtocol!, inContext: context)
		}
	}
    
    private func createDefaultHealthSessionsForSessionEvent(DefaultSessionEvent event: CIDefaultSession, inContext context: NSManagedObjectContext) {
        
        var count = event.protocols!.array.count
        
        for eventProtocol in event.protocols!.array as! [CIDefaultSessionProtocol] {
            
            /*
             Create a health session protocol
             */
            let modelProtocol = Protocol(persistentProtocol: eventProtocol)
            let sessionProtocol = CIDefaultSessionProtocol.MR_createEntityInContext(context)
            modelProtocol.setupPersistentProtocol(sessionProtocol!, inContext: context)
            let sessionidentifier = event.identifier
            let sessionElements = event.defaultSessionElements
            /*
             Create and setup a health session
             */
            let _ = CIDefaultSession(targetProtocol: sessionProtocol!, insertIntoManagedObjectContext: context,identifier: sessionidentifier!,withsessionelements:sessionElements!,withName:event.name!,withOrder:count)
            //Protocol order to track the sequence of protocols
            count = count - 1
        }
    }

    /*
     Update default health session protocols so that anything that is updated in the carebuilder is reflected on the device
     
     */
    private func UpdateDefaultHealthSessionsForSessionEvent(DefaultSessionEvent event: CIDefaultSession, inContext context: NSManagedObjectContext) {
        
        var count = event.protocols!.array.count
        
        for eventProtocol in event.protocols!.array as! [CIDefaultSessionProtocol] {
            
            /*
             Create a health session protocol
             */
            let modelProtocol = Protocol(persistentProtocol: eventProtocol)
            let sessionProtocol = CIDefaultSessionProtocol.MR_findFirstOrCreateByAttribute("identifier", withValue: modelProtocol.identifier, inContext: context)
            modelProtocol.setupPersistentProtocol(sessionProtocol, inContext: context)
            let sessionidentifier = event.identifier
            /*
             Create and setup a health session
             */
            let alldefaultSessions = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
            let currentdefaultSession = alldefaultSessions.filter{
               ($0.relatedProtocol != nil) && ($0.relatedProtocol!.identifier == eventProtocol.identifier)
            }
            
           // print("Iteration done")
            if currentdefaultSession.count > 0 {
                let defaultSession = currentdefaultSession[0]
                defaultSession.relatedProtocol = sessionProtocol
                defaultSession.identifier = sessionidentifier
                defaultSession.protocolOrder = count
            }
            
            count = count - 1

        }
    }

	
	private let operationQueue: NSOperationQueue
}
