//
//  CIHealthSessionManager.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/6/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

//MARK:- Main class

class CIHealthSessionManager : NSObject, CIHealthSessionPatientInfoConsumer {

	static let sharedManager: CIHealthSessionManager = {
		
		let delegate = CIAppDelegate.sharedDelegate()
		let manager = CIHealthSessionManager(isolationQueue: delegate.isolationQueue, persistenceOperationQueue: delegate.persistenceBackgroundProcessingQueue)
		
		return manager
	}()

	private init(isolationQueue anIsolationQueue: NSOperationQueue, persistenceOperationQueue aPersistenceOperationQueue: NSOperationQueue) {
		
		isolationQueue = anIsolationQueue
		persistenceManager = HealthSessionPersistenceManager(operationQueue: aPersistenceOperationQueue)
		
		super.init()
		
//		let notificationCenter = NSNotificationCenter.defaultCenter()
//		notificationCenter.addObserver(self, selector:#selector(updateNotifications), name:NOTIFICATION_SESS_NOTE_UPDATE, object:nil)
	}

//	deinit {
//		NSNotificationCenter.defaultCenter().removeObserver(self)
//	}
	
	/**
	Retrieves the set of upcoming calendar events
	*/
	func getUpcomingCalendarEventOccurrences(completion: ([CICalendarEventOccurrence])->Void) {
		
		let isolatedClosure = {
			
			(operationCompletion: Void->Void) in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			/*
			Retrieve the set of upcoming calendar events
			*/
			let now = NSDate()
			self.retrieveUpcomingCalendarEventOccurrencesWithCurrentDate(now) {
				
				(occurrences: [CalendarEventOccurrence]) in
				
				/*
				This should be refactored - we shouldn't mess with persistency here
				*/
				let predicate = NSPredicate(format: "identifier IN %@", occurrences.map {$0.identifier})
				let persistentOccurrences = CICalendarEventOccurrence.MR_findAllSortedBy(self.occurrencesSortingKey, ascending: true, withPredicate: predicate) as! [CICalendarEventOccurrence]
				
				completion(persistentOccurrences)
				operationCompletion()
			}
		}
		
		let operation = CIAsyncronousOperation(closure: isolatedClosure)
		operation.name = "Getting Upcoming Calendar Event Occurrences"
		
		isolationQueue.addOperation(operation)
	}
	
	/**
	Fetch calendar Item for identifier
	
	- Returns: An instance of CICalendarEventOccurrence that corresponds to the identifier, or nil
	*/
	func calendarItemForId(identifier: String) -> CICalendarEventOccurrence? {
		
		let result = CICalendarEventOccurrence.MR_findFirstByAttribute("identifier", withValue: identifier)
		return result
	}
	
	/**
		Finds overdue health sessions
	
		- Returns: NSArray
	*/
	func getPendingHealthSessions() -> NSArray {

		let predicate = NSPredicate(format: "(((calendarItem.expirationDate != NULL AND calendarItem.expirationDate < %@) OR completionDate != NULL) AND (submissionDate = NULL))", argumentArray: [NSDate()])
		
//		let dateSort = NSSortDescriptor(key: "expirationDate", ascending: true)
//		let orderSort = NSSortDescriptor(key: "order", ascending:  true)
		
        let results = CIHealthSession.MR_findAllWithPredicate(predicate) as! [CIHealthSession]
        
		let sortedResults = results.sort {
			
			var result: Bool!
			
			let session0 = $0.0
			let session1 = $0.1
			
			let occurrence0 = session0.calendarItem!
			let occurrence1 = session1.calendarItem!
			
			if occurrence0 != occurrence1 {
				
				/*
				Schedule date of the corresponding calendar event occurrences
				*/
				let comparisonResult = occurrence0.scheduleDate!.compare(occurrence1.scheduleDate!)
				result = comparisonResult == .OrderedAscending
			}
			else {
				
				/*
				Indexes of health sessions inside their calendar item
				*/
				let index0 = occurrence0.healthSessions!.indexOfObject(session0)
				let index1 = occurrence1.healthSessions!.indexOfObject(session1)
				result = index0 < index1
			}
			
			return result
		}
			
        return sortedResults
	}
    
    
    /**
     Finds overdue health sessions
     
     - Returns: NSArray
     */
    func getPendingDefaultSessions(withProtocol:CIDefaultSessionProtocol) -> NSArray {
        
        let predicate = NSPredicate(format: "relatedProtocol = %@",argumentArray: [withProtocol])

        let results = CIDefaultSession.MR_findAllWithPredicate(predicate) as? [CIDefaultSession]
 
        return results!
    }
    
    
    /**
     Builds a default session element for a question
     
     - Parameter question: the protocol question to base the element on
     - Parameter session: the health session to build the element in
     
     - Returns: CIDefaultSessionElement
     */
    func getElementForQuestioninDefaultSessionMeasurement(question:CIProtocolElement, session:CIDefaultSession, context: NSManagedObjectContext!) -> CIDefaultSessionElement? {
        
        var element : CIDefaultSessionElement?
        let elements = session.defaultSessionElements
        let predicate = NSPredicate(format:"protocolElementId == %@", argumentArray:[question.identifier!])
        let hits = elements?.filteredOrderedSetUsingPredicate(predicate)
        
        if let existingElement = hits?.lastObject as! CIDefaultSessionElement? {
            element = existingElement
        } else {
            
            if let newElement = CIDefaultSessionElement(fromQuestion:question, context:context) as CIDefaultSessionElement? {
                
                element = newElement
                element?.ciDefaultSession = session
                session.defaultSessionElements?.addObject(element!)
                
            }
        }
        
        return element
    }
    


    
	private func updateNotificationsForUpcomingOccurrences(upcomingOccurrences: [CICalendarEventOccurrence]) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)) {
			CISessionNotificationManager.syncSessionNotficationsWithUpcomingCalendarEventOccurrences(upcomingOccurrences)
		}
	}
    
    /*
     Update the default session notifications from here
     */
    
    private func updateNotificationsForDefaultSession(defaultSession: [DefaultHealthSession]) {
        
  //      assert(NSThread.isMainThread(), "must be the main thread")
        
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)) {
            CISessionNotificationManager.syncSessionNotficationsWithUpcomingDefaultSessions(defaultSession)
        }
    }

	
	/**
	Fetch and upload all the expired and completed health sessions. Cleanup the system from fully-submitted event occurrences (all sessions of which have been submitted)
	*/
	func uploadPendingHealthSessions(completion: ((success: Bool, newData: Bool?, error: NSError?)->Void)?) -> Void {
		
		assert(NSThread.isMainThread(), "should be main thread")
		
		guard let cId = patientDelegate?.customerId, let pId = patientDelegate?.patientId else {
			
			completion?(success: false, newData: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "can not retrieve customer and patient identifiers"]))
			return
		}
		
		/*
		Retrieve all the sessions that are needed to be processes
		*/
		let pendingHealthSessions = getPendingHealthSessions()
		
		/*
		Filter out any health sessions that are already in the process of posting
		*/
		let postingHealthSessions = pendingHealthSessions.filter {
            !postingHealthSessionIDs.contains($0.objectID)
        }

		guard postingHealthSessions.count > 0 else {
			
			completion?(success: true, newData: false, error: nil)
			return
		}
		
		/*
		Add the new posting sessions into the list
		*/
		postingHealthSessionIDs += postingHealthSessions.map {$0.objectID}
		
		/*
		Internal requests completion handling logic
		*/
		var finishedRequestsCount = 0
		var overallSuccess = true
		var lastError: NSError?
		
		let internalCompletion = {
			
			(healthSession: CIHealthSession, success: Bool, error: NSError?) in

	//		assert(NSThread.isMainThread(), "should be main thread")
				
				overallSuccess = overallSuccess && success
				if !success {
					lastError = error
				}
				finishedRequestsCount += 1
				
			/*
			Remove the session from the list of posting sessions
			*/
			self.postingHealthSessionIDs = self.postingHealthSessionIDs.filter {$0 != healthSession.objectID}
				
			if finishedRequestsCount == postingHealthSessions.count {

				/*
				All sessions have been processed
				*/
				completion?(success: overallSuccess, newData: true, error: lastError)
			}
		}
							
		/*
		Perform the actual requests
		*/
		for session in postingHealthSessions as! [CIHealthSession] {

			if let calendarItemId = session.calendarItem?.identifier,
				let protocolId = session.relatedProtocol?.identifier {
				
				if let _ = session.startDate {
				
					// call to submit unsubmitted sessions
					self.postPendingMediaInSession(session) {
						
						(success, error) -> Void in
						
						assert(NSThread.isMainThread(), "should be main thread")
						
						self.postSession(calendarItemId, protocolId:protocolId) {
							
							(success: Bool, error: NSError?) in
							
				//			assert(NSThread.isMainThread(), "should be main thread")
							
							internalCompletion(session, success, error)
						}
					}
				}
				else {

					print("posting adherence Missed for \(protocolId)")
					
					// call to adherence service to mark session as Missed
					session.postAdherence(pId, customerId: cId, status: "Missed") {
						
						(success, error) -> Void in

						// Save a submissionDate to prevent reprocessing adherence
						MagicalRecord.saveWithBlock(
							{
							(context: NSManagedObjectContext!) -> Void in

							if let session = self.getSessionFromCalId(calendarItemId, protocolId:protocolId, inContext: context) {
									
								session.submissionDate = NSDate()
							}
							},
							
							completion: {
								
								(success: Bool, error: NSError?) in
								
								assert(NSThread.isMainThread(), "should be main queue")
								
								internalCompletion(session, success, error)
						})
						}
					}
				}
			else {
				
				internalCompletion(session, false, NSError(domain: "", code: 0, userInfo: ["reason" : "invalid session data"]))
			}
		}
	}
    
    
    /**
     A temporary solution to track health sessions that are currenlty being posted. This is used to prevent posting duplicate health sessions
     */
    var postingHealthSessionIDs: [NSManagedObjectID] = []
    
    func processStartedAdherence(session:CIHealthSession!)
    {
        
        if let cId = patientDelegate?.customerId, let pId = patientDelegate?.patientId {
            
            // call to adherence service to mark session as started
            session.postAdherence(pId, customerId:cId, status:"Started",
                                  completionHandler: {
                                    (success, error) -> Void in
                                    
                                    print("adherence started posted for: \(pId), \(cId) success: \(success)")
            })
        }
    }
    

    
    /**
     Fetch and upload the completed default health sessions. Cleanup the system from fully-submitted event occurrences (all sessions of which have been submitted)
     */
    func uploadDefaultSessions(withProtocol:CIDefaultSessionProtocol,completion: ((success: Bool, newData: Bool?, error: NSError?)->Void)?) -> Void {
        
        assert(NSThread.isMainThread(), "should be main thread")
        
        guard let cId = patientDelegate?.customerId, let pId = patientDelegate?.patientId else {
            
            completion?(success: false, newData: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "can not retrieve customer and patient identifiers"]))
            return
        }
        
        /*
         Retrieve all the sessions that are needed to be processes
         */
        let pendingHealthSessions = getPendingDefaultSessions(withProtocol)
        
        /*
         Filter out any health sessions that are already in the process of posting
         */
        let postingHealthSessions = pendingHealthSessions//.filter {!postingHealthSessionIDs.contains($0.objectID)}
        
        guard postingHealthSessions.count > 0 else {
            
            completion?(success: true, newData: false, error: nil)
            return
        }
        
        /*
         Add the new posting sessions into the list
         */
        postingHealthSessionIDs += pendingHealthSessions.map {$0.objectID}
        
        /*
         Internal requests completion handling logic
         */
        var finishedRequestsCount = 0
        var overallSuccess = true
        var lastError: NSError?
        
        let internalCompletion = {
            
            (healthSession: CIDefaultSession, success: Bool, error: NSError?) in
            
            assert(NSThread.isMainThread(), "should be main thread")
            
            overallSuccess = overallSuccess && success
            if !success {
                lastError = error
            }
            finishedRequestsCount += 1
            
            /*
             Remove the session from the list of posting sessions
             */
            self.postingHealthSessionIDs = self.postingHealthSessionIDs.filter {$0 != healthSession.objectID}
            
            if finishedRequestsCount == pendingHealthSessions.count {
                
                /*
                 All sessions have been processed
                 */
                completion?(success: overallSuccess, newData: true, error: lastError)
            }
        }
        
        /*
         Perform the actual requests
         */
        for session in pendingHealthSessions as! [CIDefaultSession] {
            
            let DSprotocol = session.relatedProtocol
            
            if let protocolId = DSprotocol!.identifier {
                
                    // call to submit unsubmitted sessions
                    self.postPendingMediaInDefaultSession(session) {
                        
                        (success, error) -> Void in
                        
                        assert(NSThread.isMainThread(), "should be main thread")
                        
                        self.postDefaultSession(protocolId) {
                            
                            (success: Bool, error: NSError?) in
                            
                            assert(NSThread.isMainThread(), "should be main thread")
                            
                            internalCompletion(session, success, error)
                        }
                    }
            }
            else {
                
                internalCompletion(session, false, NSError(domain: "", code: 0, userInfo: ["reason" : "invalid session data"]))
            }
        }
    }
    
	/*
	Retrieves the set of upcoming health sessions
	*/
	private func getUpcomingHealthSessions(completion: ([CIHealthSession])->Void) {
		
		let isolatedClosure = {
			
			(operationCompletion: Void->Void) in
				
			assert(NSThread.isMainThread(), "Must be the main thread")
			
			/*
			Consider to move this out of the main thread
			*/
			let predicate = NSPredicate(format: "(completionDate = nil) AND (calendarItem.expirationDate = nil OR calendarItem.expirationDate > %@)", argumentArray: [NSDate()])
			
			let results = CIHealthSession.MR_findAllWithPredicate(predicate) as! [CIHealthSession]
			
			let sortedResults = results.sort {
				
				var result: Bool!
				
				let session0 = $0.0
				let session1 = $0.1
				
				let occurrence0 = session0.calendarItem!
				let occurrence1 = session1.calendarItem!
				
				if occurrence0 != occurrence1 {
				
					/*
					Schedule date of the corresponding calendar event occurrences
					*/
					let comparisonResult = occurrence0.scheduleDate!.compare(occurrence1.scheduleDate!)
					result = comparisonResult == .OrderedAscending
				}
				else {
					
					/*
					Indexes of health sessions inside their calendar item
					*/
					let index0 = occurrence0.healthSessions!.indexOfObject(session0)
					let index1 = occurrence1.healthSessions!.indexOfObject(session1)
					result = index0 < index1
				}
				
				return result
			}
			
			completion(sortedResults)
			operationCompletion()
		}
		
		let operation = CIAsyncronousOperation(closure: isolatedClosure)
		operation.name = "Getting Upcoming Health Sessions"
		
		isolationQueue.addOperation(operation)
	}
    
    /*
     Get the default sessions also in the same check for health Session
     */
    private func getDefaultHealthSessions(completion: ([CIDefaultSession])->Void) {
        
        let isolatedClosure = {
            
            (operationCompletion: Void->Void) in
            
            assert(NSThread.isMainThread(), "Must be the main thread")
            let context:NSManagedObjectContext = CIContextManager.sharedManager.foregroundManagedObjectContext
            /*
             Consider to move this out of the main thread
             */
            //let predicate = NSPredicate(format: "identifier != nil")
            
            let results = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
                       
           // completion(results)
            completion(results)
            operationCompletion()
        }
        
        let operation = CIAsyncronousOperation(closure: isolatedClosure)
        operation.name = "Fetching Default Health Sessions"
        
        isolationQueue.addOperation(operation)
    }
    
    private func getDefaultHealthSessionsWithProtocol(completion: ([CIDefaultSession])->Void) {
        
        let isolatedClosure = {
            
            (operationCompletion: Void->Void) in
            
            assert(NSThread.isMainThread(), "Must be the main thread")
            let context:NSManagedObjectContext = CIContextManager.sharedManager.foregroundManagedObjectContext
            /*
             Consider to move this out of the main thread
             */
 
            let results = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
            
            let sessions = results.filter{ $0.relatedProtocol != nil}
            
            let orderofProtocols = results.filter{$0.relatedProtocol == nil}
            
            var reaarangeProtocols = [String]()
            
            var orderedDefaultSession = [CIDefaultSession]()

            if orderofProtocols.count > 0 {
               
                let protocolsofDefaultsession = orderofProtocols.first!.protocols
                
                for protocols in protocolsofDefaultsession!{
                    reaarangeProtocols.append(protocols.identifier!)
                }
 
                for defaultSessionProtocol in reaarangeProtocols{
                    let orderedSession = sessions.filter{$0.relatedProtocol!.identifier == defaultSessionProtocol}
                    if(orderedSession.count > 0){
                        orderedDefaultSession.append(orderedSession.first!)}
                }
                
                let defaultSessionsUnanswered = orderedDefaultSession.filter{$0.isExecuted != 1}
                
                let defaultSessions = defaultSessionsUnanswered.sort{
                    $0.protocolOrder?.intValue > $1.protocolOrder?.intValue
                }

                completion(defaultSessions)
                operationCompletion()

            }
            else{
                
                completion(orderedDefaultSession)
                operationCompletion()
            }

        }
        
        let operation = CIAsyncronousOperation(closure: isolatedClosure)
        operation.name = "Fetching Default Health Sessions"
        
        isolationQueue.addOperation(operation)
    }



	private func processIncompleteAdherence(session: CIHealthSession, patientId: String!, customerId: Int, completion: ((success: Bool, error: NSError?)->Void)?) {

		session.completionDate = NSDate()
		session.completionTimeZone = NSTimeZone.localTimeZone().name

		// call to adherence service to mark session as partially complete
		session.postAdherence(patientId, customerId:customerId, status:"PartiallyCompleted") {
			
			(success, error) -> Void in
			completion?(success: success, error: error)
		}
	}
	
	private func processCompleteAdherence(session:CIHealthSession!, patientId:String!, customerId:Int, completion: ((success: Bool, error: NSError?)->Void)?) {
		
		// call to adherence service to mark session as completed
		session.postAdherence(patientId, customerId:customerId, status:"Completed") {

			(success, error) -> Void in
			completion?(success: success, error: error)
		}
	}

    private func processCompleteAdherenceforDefaultSession(session:CIDefaultSession!, patientId:String!, customerId:Int, completion: ((success: Bool, error: NSError?)->Void)?) {
        
        // call to adherence service to mark session as completed
//        session.postAdherence(patientId, customerId:customerId, status:"Completed") {
//            
//            (success, error) -> Void in
//            completion?(success: success, error: error)
//        }
    }

	/**
		Posts a notification that new data has been updated
	*/
	func notifyDataChanged() {
		if UIApplication.sharedApplication().applicationState == UIApplicationState.Active {
			// Short delay to let core data finish syncing
			let delay = dispatch_time(DISPATCH_TIME_NOW, Int64(0.25 * Double(NSEC_PER_SEC)))
			dispatch_after(delay, dispatch_get_main_queue(), {

				// Queue and coalesce notifications to reduce overlap of duplicates.
				let notification = NSNotification(name: NOTIFICATION_DATA_UPDATED, object: self)
				NSNotificationQueue.defaultQueue().enqueueNotification(notification,
					postingStyle: .PostWhenIdle,
					coalesceMask: .CoalescingOnName,
					forModes: nil)
			})
		}
	}
	
	func notifySessionsChanged() {
		notifyDataChanged()

		dispatch_async(dispatch_get_main_queue(), {
			let sessNote = NSNotification(name: NOTIFICATION_SESS_NOTE_UPDATE, object: self)
			NSNotificationQueue.defaultQueue().enqueueNotification(sessNote,
				postingStyle: .PostASAP,
				coalesceMask: .CoalescingOnName,
				forModes: nil)
		})
	}
	
	/**
		Finds the user's next health session to be taken
	
		- Returns: CIHealthSession
	*/
	func getNextAvailableHealthSession(completion: (CIHealthSession?)->Void) {
		
		getUpcomingHealthSessions {
			
			(sessions: [CIHealthSession]) in
			completion(sessions.first)
		}
        
	}
    
    func getDefaultHealthSessionWithProtocol(completion: (CIDefaultSession?) -> Void)
    {
        getDefaultHealthSessionsWithProtocol{
        
            (sessions: [CIDefaultSession]) in
            completion(sessions.first)
        }
    }
    
    /* 
     Find if the user has a default health session. IF yes fetch the session
    */
    func getDefaultHealthSession(completion: (CIDefaultSession?)->Void) {
        
        getDefaultHealthSessions{
            
            (sessions: [CIDefaultSession]) in
            completion(sessions.first)
        }
        
    }
	/**
		Finds the session for a specific protocol in a specific calendar
	
		- Returns: CIHealthSession
	*/
    func getSessionFromCalId(calendarItemId:String!, protocolId:String!, inContext context :NSManagedObjectContext) -> CIHealthSession? {
		let query = "(calendarItem.identifier = %@) AND (relatedProtocol.identifier = %@)"
		let params = [calendarItemId, protocolId]
		let predicate = NSPredicate(format:query, argumentArray:params)
        return CIHealthSession.MR_findFirstWithPredicate(predicate, inContext: context)
	}
	
    
    /**
     Finds the session for a specific protocol in a specific calendar
     
     - Returns: CIHealthSession
     */
    func getDefaultSessionforSaving(inContext context :NSManagedObjectContext) -> CIDefaultSession? {

        let allDefaultSessions = CIDefaultSession.MR_findAllInContext(context) as? [CIDefaultSession]
        return allDefaultSessions![0]
    }

    
    /**
     Finds the session for a specific protocol in a specific calendar
     
     - Returns: CIHealthSession
     */
    func getDefaultSessionforSavingwithProtocol(WithPid pid:String!, inContext context :NSManagedObjectContext) -> CIDefaultSession? {
        
        let query = "relatedProtocol.identifier = %@"
        let param = [pid]
        let predicate = NSPredicate(format:query, argumentArray:param)

        let allDefaultSessions = CIDefaultSession.MR_findFirstWithPredicate(predicate, inContext: context)
        return allDefaultSessions
    
    }

	/**
		Finds the next session from a calendar item
	
		- Parameter calendarItemId: Id if calendar event to look in
		- Parameter protocolId: The current session's protocol id
	
		- Returns: CIHealthSession
	*/
	func getNextSessionFromCalId(calendarItemId:String!, context: NSManagedObjectContext) -> CIHealthSession? {
		
		let occurrence = CICalendarEventOccurrence.MR_findFirstByAttribute("identifier", withValue: calendarItemId, inContext: context)
		guard let sessions = occurrence!.healthSessions?.array as? [CIHealthSession] else {
			return nil
		}
		
		var session : CIHealthSession?
		let sessionIndex = sessions.indexOf {$0.completionDate == nil}
		if let index = sessionIndex {
			session = sessions[index]
		}
		
		return session
	}

	/**
		Gets the next unanswered session element in a session
	
		- Parameter session: The health session to look in
	
		- Returns: the next session element in the session (or nil if at the end)
	*/
	func getNextQuestionInSession(session: CIHealthSession, context: NSManagedObjectContext?) -> CIProtocolElement? {

		var nextQuestion: CIProtocolElement?

		let currentSession = context != nil ? session.MR_inContext(context!) : session
		let ciProtocol = currentSession!.relatedProtocol
        
		if let element = currentSession!.sessionElements?.lastObject as? CIHealthSessionElement {
			
            let lastId = element.protocolElementId

			if let elementValue = element.values?.firstObject as? CIHealthSessionElementValue {
				
				if elementValue.type == "SelectionAnswer", let answerId = elementValue.value {
					
					nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:answerId)
					
				} else if elementValue == "ScaleAnswer", let answerValue = elementValue.value {
					
					let intValue = Int(answerValue)
					nextQuestion = ciProtocol!.nextQuestionFromRangeValue(lastId, selectedValue:intValue)
					
                }
			} else if element.answeredDate == nil { // Question started but no answered yet
				
				nextQuestion = ciProtocol!.elementByProtocolElementId(element.protocolElementId)
				
			} else { // Question canceled / skipped
				
				nextQuestion = ciProtocol!.nextDefaultQuestion(element.protocolElementId)

			}
			
			// Default lookup for non branching question types
			if nextQuestion == nil {
				nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:nil)
			}
		}
        else if (currentSession!.sessionElements?.firstObject as? CIHealthSessionElement) != nil
        {
            
        }
        else if nextQuestion == nil {
			nextQuestion = ciProtocol!.firstQuestion()
            
            if nextQuestion == nil {
                let ciProtocol = currentSession!.relatedProtocol
                
                let mainContext = NSManagedObjectContext.MR_defaultContext()
                
                let existingProtocol = CIProtocol.MR_findAllInContext(mainContext) as! [CIProtocol]
                let currentProtocol = existingProtocol.filter{
                    $0.identifier == currentSession!.relatedProtocol!.identifier
                }
                
                let protocolWithELements = currentProtocol.filter{ $0.protocolElements.count > 0}
                
                if protocolWithELements.count > 0 {
                    
                    let protocolsforsession = protocolWithELements.first!.protocolElements
                    
                    ciProtocol!.protocolElements = protocolsforsession
                    ciProtocol!.eTag = protocolWithELements.first!.eTag
                    ciProtocol!.isPrivate = protocolWithELements.first!.isPrivate
                    ciProtocol!.firstProtocolElementId = protocolWithELements.first!.firstProtocolElementId
                    ciProtocol!.name = protocolWithELements.first!.name
                    
                    mainContext.MR_saveToPersistentStoreAndWait()
                    nextQuestion = ciProtocol!.firstQuestion()
                }

            }
            
		}
		
		return nextQuestion
	}
    
    
    func getNextQuestionAfterSkippingDefaultSession(session: CIDefaultSession, context: NSManagedObjectContext?,withidentifier identifier:String) -> CIProtocolElement? {
        
        var nextQuestion: CIProtocolElement?
        
        let currentSession = context != nil ? session.MR_inContext(context!) : session
        let ciProtocol = currentSession!.relatedProtocol
        
        if let element = currentSession!.defaultSessionElements?.lastObject as? CIDefaultSessionElement {
            
            let lastId = element.protocolElementId
            
            if let elementValue = element.values?.firstObject as? CIDefaultSessionElementValue {
                
                if elementValue.type == "SelectionAnswer", let answerId = elementValue.value {
                    
                    nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:answerId)
                    
                } else if elementValue == "ScaleAnswer", let answerValue = elementValue.value {
                    
                    let intValue = Int(answerValue)
                    nextQuestion = ciProtocol!.nextQuestionFromRangeValue(lastId, selectedValue:intValue)
                    
                }
            } else if element.answeredDate == nil { // Question started but no answered yet
                
                nextQuestion = ciProtocol!.elementByProtocolElementId(element.protocolElementId)
                
            } else { // Question canceled / skipped
                
                nextQuestion = ciProtocol!.nextDefaultQuestion(element.protocolElementId)
                
            }
            // Default lookup for non branching question types
            if nextQuestion == nil {
                nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:nil)
            }
        }
        
        /* Unsupported Type is the first question*/
        if nextQuestion == nil {
            
            let elements = ciProtocol!.protocolElements
            let currentQuestion  = elements.filter{$0.identifier == ciProtocol!.firstProtocolElementId}
            let currentProtocol = currentQuestion.first as? CIProtocolElement
            let nextQuestionProtocolElementId = currentProtocol!.nextProtocolElementId
            let protocolQuestion:CIProtocol = ciProtocol!
            let nextQuestionElementId = protocolQuestion.elementByProtocolElementId(nextQuestionProtocolElementId)
            return nextQuestionElementId
            
        }

        if nextQuestion?.nextProtocolElementId == nil {
            CIHealthSessionManager.sharedManager.completeDefaultHealthSession(session, context:context,relatedProtocol:ciProtocol!)
        }
        else{
            let protocolelementID = nextQuestion?.nextProtocolElementId
            let protocolQuestion:CIProtocol = ciProtocol!
            let nextQuestionElementId = protocolQuestion.elementByProtocolElementId(protocolelementID)
            return nextQuestionElementId
        }
        
        return nextQuestion
    }
    
    
    func getNextQuestionAfterSkipping(session: CIHealthSession, context: NSManagedObjectContext?,withidentifier identifier:String) -> CIProtocolElement? {
        
        var nextQuestion: CIProtocolElement?
        
        let currentSession = context != nil ? session.MR_inContext(context!) : session
        let ciProtocol = currentSession!.relatedProtocol
        
        if let element = currentSession!.sessionElements?.lastObject as? CIHealthSessionElement {
            
            let lastId = element.protocolElementId
            
            if let elementValue = element.values?.firstObject as? CIHealthSessionElementValue {
                
                if elementValue.type == "SelectionAnswer", let answerId = elementValue.value {
                    
                    nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:answerId)
                    
                } else if elementValue == "ScaleAnswer", let answerValue = elementValue.value {
                    
                    let intValue = Int(answerValue)
                    nextQuestion = ciProtocol!.nextQuestionFromRangeValue(lastId, selectedValue:intValue)
                    
                }
            } else if element.answeredDate == nil { // Question started but no answered yet
                
                nextQuestion = ciProtocol!.elementByProtocolElementId(element.protocolElementId)
                
            } else { // Question canceled / skipped
                
                nextQuestion = ciProtocol!.nextDefaultQuestion(element.protocolElementId)
                
            }
            
            // Default lookup for non branching question types
            if nextQuestion == nil {
                nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:nil)
            }
        }
        
        /* Unsupported Type is the first question*/
        if nextQuestion == nil {
            
            let elements = ciProtocol!.protocolElements
            let currentQuestion  = elements.filter{$0.identifier == ciProtocol!.firstProtocolElementId}
            let currentProtocol = currentQuestion.first as? CIProtocolElement
            let nextQuestionProtocolElementId = currentProtocol!.nextProtocolElementId
            let protocolQuestion:CIProtocol = ciProtocol!
            let nextQuestionElementId = protocolQuestion.elementByProtocolElementId(nextQuestionProtocolElementId)
            return nextQuestionElementId
            
        }
        
        /*Unsupported Type is the last question*/
        if nextQuestion?.nextProtocolElementId == nil {
            CIHealthSessionManager.sharedManager.completeSession(currentSession, context:context)
        }
        /*Unsupported type in between the questions*/
        else
        {
            let protocolelementID = nextQuestion?.nextProtocolElementId
            let protocolQuestion:CIProtocol = ciProtocol!
            let nextQuestionElementId = protocolQuestion.elementByProtocolElementId(protocolelementID)
            return nextQuestionElementId
        }
        
        return nextQuestion
    }
    
    /**
     Gets the next unanswered session element in a session
     
     - Parameter session: The default health session to look in
     
     - Returns: the next session element in the session (or nil if at the end)
     */
    func getNextQuestionInDefaultSession(session: CIDefaultSession, context: NSManagedObjectContext?) ->CIProtocolElement? {
        
        var nextQuestion: CIProtocolElement?
        
        let currentSession = context != nil ? session.MR_inContext(context!) : session
        let ciProtocol = currentSession!.relatedProtocol

        
        if let element = currentSession!.protocols?.lastObject as? CIDefaultSessionElement {
            
            let lastId = element.protocolElementId
            
            if let elementValue = element.values?.firstObject as? CIDefaultSessionElementValue {
                
                if elementValue.type == "SelectionAnswer", let answerId = elementValue.value {
                    
                    nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:answerId)
                    
                } else if elementValue == "ScaleAnswer", let answerValue = elementValue.value {
                    
                    let intValue = Int(answerValue)
                    nextQuestion = ciProtocol!.nextQuestionFromRangeValue(lastId, selectedValue:intValue)
                    
                }
            } else if element.answeredDate == nil { // Question started but no answered yet
                
                nextQuestion = ciProtocol!.elementByProtocolElementId(element.protocolElementId)
                
            } else { // Question canceled / skipped
                
                nextQuestion = ciProtocol!.nextDefaultQuestion(element.protocolElementId)
                
            }
            
            // Default lookup for non branching question types
            if nextQuestion == nil {
                nextQuestion = ciProtocol!.nextQuestionFromSelection(lastId, selectedAnswerId:nil)
            }
        }
        else if nextQuestion == nil {
            
            nextQuestion = ciProtocol!.firstQuestion()
            
            if nextQuestion == nil {
                let ciProtocol = currentSession!.relatedProtocol
                let mainContext = NSManagedObjectContext.MR_defaultContext()
                let existingProtocol = CIProtocol.MR_findAllInContext(mainContext) as! [CIProtocol]
                let currentProtocol = existingProtocol.filter{
                    $0.identifier == currentSession!.relatedProtocol!.identifier
                }
                
                let protocolWithELements = currentProtocol.filter{ $0.protocolElements.count > 0}
              
                if protocolWithELements.count > 0 {
                    
                    let protocolsforsession = protocolWithELements.first!.protocolElements
                    ciProtocol!.protocolElements = protocolsforsession
                    ciProtocol!.eTag = protocolWithELements.first!.eTag
                    ciProtocol!.isPrivate = protocolWithELements.first!.isPrivate
                    ciProtocol!.firstProtocolElementId = protocolWithELements.first!.firstProtocolElementId
                    ciProtocol!.name = protocolWithELements.first!.name
                    mainContext.MR_saveToPersistentStoreAndWait()
                    nextQuestion = ciProtocol!.firstQuestion()
                }
                
            }
            
        }
        
        return nextQuestion
    }

	
    func setAssessmentMediaAndProgress(element:CIHealthSessionElement, context:NSManagedObjectContext) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let session = element.ciSession {
                
			element.answeredDate = NSDate()
			element.answeredTimeZone = NSTimeZone.localTimeZone().name
                
			// Value is handled / set asynchonously after media upload...
                
			nextQuestion = self.getNextQuestionInSession(session, context:context)
                
		}
        
        return nextQuestion
        
    }

    func setAssessmentMediaAndProgressForDefaultSession(element:CIDefaultSessionElement, context:NSManagedObjectContext) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let session = element.ciDefaultSession {

            nextQuestion = self.getNextQuestionInDefaultSession(session, context:context)
            
        }
        
        return nextQuestion
        
    }

    
	/**
		Saves the selected answer and loads the next question
	
		- Parameter currentQuestionId: The ID of the current question
		- Parameter selectedAnswerId: The (optional) ID of the selected Answer
	
		- Returns: the next question in the protocol (or nil if at the end)
	*/
	func setSelectedAnswerAndProgress(element:CIHealthSessionElement, selectedAnswer:CISelectionAnswerChoice, context:NSManagedObjectContext!) -> CIProtocolElement? {

		var nextQuestion : CIProtocolElement?
		
		if let localElement = element.MR_inContext(context),
			let session = localElement.ciSession,
			let currentProtocol = session.relatedProtocol
		{
			nextQuestion = currentProtocol.nextQuestionFromSelection(localElement.protocolElementId, selectedAnswerId:selectedAnswer.identifier)
			
			// Add value in local context
			
			let value = CIHealthSessionElementValue(fromAnswer:selectedAnswer, context:context)
			value.ciSessionElement = localElement
			localElement.answeredDate = NSDate()
			localElement.answeredTimeZone = NSTimeZone.localTimeZone().name
			
			if let alert = self.getAlertForSelection(localElement.protocolElementId!, sessionProtocol:currentProtocol, selectedAnswerId:selectedAnswer.identifier, context:context) {
				localElement.alert = alert
			}
			
			if nextQuestion == nil {
				self.completeSession(session, context:context)
			}
		}
	
		// TODO: Consider non core data entity objects..
		return nextQuestion

	}
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setSelectedAnswerAndProgressforDefaultSession(element:CIDefaultSessionElement, selectedAnswer:CISelectionAnswerChoice, context:NSManagedObjectContext!) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let localElement = element.MR_inContext(context),
            let session = localElement.ciDefaultSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0] as? CIDefaultSessionProtocol
        {
            nextQuestion = currentProtocol.nextQuestionFromSelection(localElement.protocolElementId, selectedAnswerId:selectedAnswer.identifier)
            
            // Add value in local context
            
            let value = CIDefaultSessionElementValue(fromAnswer:selectedAnswer, context:context)
            value.ciDefaultElement = localElement
            localElement.answeredDate = NSDate()
            
            if let alert = self.getAlertForSelectioninDefaultSession(localElement.protocolElementId!, sessionProtocol:currentProtocol, selectedAnswerId:selectedAnswer.identifier, context:context) {
                localElement.alert = alert
            }
            
            if nextQuestion == nil {
                self.completeDefaultHealthSession(session, context:context ,relatedProtocol:currentProtocol)
            }
        }
        
        // TODO: Consider non core data entity objects..
        return nextQuestion
        
    }

    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setSelectedAnswerAndProgressforDefaultSessionMultiselectQuestions(element:CIDefaultSessionElement, selectedAnswers:[CISelectionAnswerChoice], context:NSManagedObjectContext!) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let localElement = element.MR_inContext(context),
            let session = localElement.ciDefaultSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0] as? CIDefaultSessionProtocol
        {
            nextQuestion = currentProtocol.nextQuestionFromSelection(localElement.protocolElementId, selectedAnswerId:selectedAnswers[0].identifier)
            
            let alertArray:NSMutableArray = []
            let elementAlert:CIAlert? = CIAlert.init(fromSeverityId: "00000000-0000-0000-0000-000000000000"/*NSUUID().UUIDString*/, context: context)
            localElement.alert = elementAlert
            
            // Add value in local context
            for selectedAnswer in selectedAnswers {
                let value = CIDefaultSessionElementValue(fromAnswer:selectedAnswer, context:context)
                value.ciDefaultElement = localElement
                localElement.answeredDate = NSDate()
                
                if let alert = self.getAlertForSelectioninDefaultSession(localElement.protocolElementId!, sessionProtocol:currentProtocol, selectedAnswerId:selectedAnswer.identifier, context:context) {
                        alertArray.addObject(alert)
                        value.alertValue = alert
                    }
            }
            
            localElement.multiChoiceAlerts = NSSet().setByAddingObjectsFromArray(alertArray as [AnyObject])
            if nextQuestion == nil {
                self.completeDefaultHealthSession(session, context:context ,relatedProtocol:currentProtocol)
            }
        }
        
        // TODO: Consider non core data entity objects..
        return nextQuestion
        
    }
    
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setSelectedAnswerAndProgressforHealthSessionMultiselectQuestions(element:CIHealthSessionElement, selectedAnswers:[CISelectionAnswerChoice], context:NSManagedObjectContext!) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let localElement = element.MR_inContext(context),
            let session = localElement.ciSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0] as? CIDefaultSessionProtocol
        {
            nextQuestion = currentProtocol.nextQuestionFromSelection(localElement.protocolElementId, selectedAnswerId:selectedAnswers[0].identifier)
            
            let alertArray:NSMutableArray = []
            let elementAlert:CIAlert? = CIAlert.init(fromSeverityId:  "00000000-0000-0000-0000-000000000000", context: context)
            localElement.alert = elementAlert

            // Add value in local context
            for selectedAnswer in selectedAnswers {
                let value = CIHealthSessionElementValue(fromAnswer:selectedAnswer, context:context)
                value.ciSessionElement = localElement
                localElement.answeredDate = NSDate()
                localElement.answeredTimeZone = NSTimeZone.localTimeZone().name
                
                if let alert = self.getAlertForSelection(localElement.protocolElementId!, sessionProtocol:currentProtocol, selectedAnswerId:selectedAnswer.identifier, context:context) {
                      //  localElement.alert = alert
                        value.alertValue = alert
                        alertArray.addObject(alert)
                }
            }
            
           
            localElement.multiChoiceAlerts = NSSet().setByAddingObjectsFromArray(alertArray as [AnyObject])
            if nextQuestion == nil {
                self.completeSession(session, context:context)
            }
        }
        
        // TODO: Consider non core data entity objects..
        return nextQuestion
        
    }


	
	/**
	Saves the Measurement for the session element and advances to the next question
	
	- Returns: the next question in the protocol (or nil if at the end)
	*/
	func setMeasurement(newMeasurement: CIMeasurement?, sessionElement: CIHealthSessionElement, context: NSManagedObjectContext!) -> CIProtocolElement? {
		
		var nextQuestion : CIProtocolElement?
		var measurement = newMeasurement
		
		if let sessionElement = sessionElement.MR_inContext(context),
			let session = sessionElement.ciSession,
			let currentProtocol = session.relatedProtocol {
				
				measurement = measurement?.MR_inContext(context)
			
				/*
				Save the measurement into the session element as its value
				*/
				let value = CIHealthSessionElementValue(forMeasurement: measurement, context: context)
				value.ciSessionElement = sessionElement
				
				/*
				Set answer date for the session element
				*/
				sessionElement.answeredDate = NSDate()
				sessionElement.answeredTimeZone = NSTimeZone.localTimeZone().name
				/*
				Retrieve next protocol element (aka "question")
				*/
				nextQuestion = currentProtocol.nextQuestionForProtocolElementId(sessionElement.protocolElementId!, measurement:measurement)

		}
		
		return nextQuestion
	}
    
    
    
    /**
     Saves the Measurement for the session element and advances to the next question
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setMeasurementforDefaultSession(newMeasurement: CIMeasurement?, sessionElement: CIDefaultSessionElement, context: NSManagedObjectContext!) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        var measurement = newMeasurement
        
        if let sessionElement = sessionElement.MR_inContext(context),
            let session = sessionElement.ciDefaultSession,
            let currentProtocol = session.relatedProtocol //session.protocols![0] as? CIDefaultSessionProtocol
        {
            
            measurement = measurement?.MR_inContext(context)
            
            /*
             Save the measurement into the session element as its value
             */
            let value = CIDefaultSessionElementValue(forMeasurement: measurement, context: context)
            value.ciDefaultElement = sessionElement
            
            /*
             Set answer date for the session element
             */
            sessionElement.answeredDate = NSDate()
//            sessionElement.answeredTimeZone = NSTimeZone.localTimeZone().name
            /*
             Retrieve next protocol element (aka "question")
             */

            // WCJ - need to try a synchronous variation on this to delay and see if threading is the cause of the branching issues (HHM-351, etc)
//            let eTime = dispatch_time(DISPATCH_TIME_NOW, Int64(0.2 * Double(NSEC_PER_SEC)))
//            dispatch_after(eTime, dispatch_get_main_queue()) {
//                nextQuestion = currentProtocol.nextQuestionForProtocolElementId(sessionElement.protocolElementId!, measurement:measurement)
//            }
            nextQuestion = currentProtocol.nextQuestionForProtocolElementId(sessionElement.protocolElementId!, measurement:measurement)
            
        }
        
        return nextQuestion
    }

	
	/**
	Advances to the next question based on a measurement, but without [re]saving it or submitting it.
	Example use case being yesterday's steps from the pedometer.
	
	- Returns: the next question in the protocol (or nil if at the end)
	*/
	func useExistingMeasurement(existingMeasurement: CIMeasurement?, sessionElement: CIHealthSessionElement, context: NSManagedObjectContext!) -> CIProtocolElement? {
		
		var nextQuestion : CIProtocolElement?
		var measurement = existingMeasurement
		
		if let sessionElement = sessionElement.MR_inContext(context),
			let session = sessionElement.ciSession,
			let currentProtocol = session.relatedProtocol {
				
				measurement = measurement?.MR_inContext(context)
				
				/*
				Retrieve next protocol element (aka "question")
				*/
				nextQuestion = currentProtocol.nextQuestionForProtocolElementId(sessionElement.protocolElementId!, measurement:measurement)
				
		}
		
		return nextQuestion
	}
	
	/**
	Simply advances to the next question

	- Returns: the next question in the protocol (or nil if at the end)
	*/
	func progressWithHealthSessionElement(healthSessionElement: CIHealthSessionElement, inContext context: NSManagedObjectContext) -> CIProtocolElement? {

		var nextQuestion : CIProtocolElement?
		
		if let healthSessionElement = healthSessionElement.MR_inContext(context),
			let session = healthSessionElement.ciSession,
			let currentProtocol = session.relatedProtocol
		{
				/*
				Setup date
				*/
			healthSessionElement.answeredDate = NSDate()
			healthSessionElement.answeredTimeZone = NSTimeZone.localTimeZone().name

				/*
				Retrieve the next protocol element. No branching is allowed in this case
				*/
				nextQuestion = currentProtocol.nextQuestionFromSelection(healthSessionElement.protocolElementId, selectedAnswerId: nil)
				
				if nextQuestion == nil {
					
					completeSession(session, context: context)
				}
		}

		return nextQuestion
	}
    


    /**
     Simply advances to the next question
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func progressWithDefaultSessionElement(healthSessionElement: CIDefaultSessionElement, inContext context: NSManagedObjectContext) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let healthSessionElement = healthSessionElement.MR_inContext(context),
            let session = healthSessionElement.ciDefaultSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0] as? CIDefaultSessionProtocol
        {
            /*
             Setup date
             */
            healthSessionElement.answeredDate = NSDate()
            
            /*
             Retrieve the next protocol element. No branching is allowed in this case
             */
            nextQuestion = currentProtocol.nextQuestionFromSelection(healthSessionElement.protocolElementId, selectedAnswerId: nil)
            
            if nextQuestion == nil {
                
                completeDefaultHealthSession(session, context: context,relatedProtocol:currentProtocol)
            }
        }
        
        return nextQuestion
    }

    
    
    
	/**
	Saves the selected answer and loads the next question
	
	- Parameter currentQuestionId: The ID of the current question
	- Parameter selectedAnswerId: The (optional) ID of the selected Answer
	
	- Returns: the next question in the protocol (or nil if at the end)
	*/
	func setRangeValueAndProgress(element:CIHealthSessionElement, selectedValue:Int, context:NSManagedObjectContext!)  -> CIProtocolElement? {

		var nextQuestion : CIProtocolElement?

		if let element = element.MR_inContext(context),
			let session = element.ciSession,
			let currentProtocol = session.relatedProtocol {
			
			nextQuestion = currentProtocol.nextQuestionFromRangeValue(element.protocolElementId, selectedValue:selectedValue)
				
			let answerValue = CIHealthSessionElementValue(fromRangeValue: selectedValue, context: context)
			answerValue.ciSessionElement = element
			element.answeredDate = NSDate()
			element.answeredTimeZone = NSTimeZone.localTimeZone().name
			
			if nextQuestion == nil {
				self.completeSession(session, context:context)
			}
		}

		return nextQuestion
	}
    
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setRangeValueAndProgressforDefaultSession(element:CIDefaultSessionElement, selectedValue:Int, context:NSManagedObjectContext!)  -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciDefaultSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0]  as? CIDefaultSessionProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromRangeValue(element.protocolElementId, selectedValue:selectedValue)
            
            let answerValue = CIDefaultSessionElementValue(fromRangeValue: selectedValue, context: context)
            answerValue.ciDefaultElement = element
            element.answeredDate = NSDate()
            
            if nextQuestion == nil {
                self.completeDefaultHealthSession(session, context:context,relatedProtocol:currentProtocol)
            }
        }
        
        return nextQuestion
    }
    
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setRangeValueAndProgressforHealthSession(element:CIHealthSessionElement, selectedValue:Int, context:NSManagedObjectContext!)  -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0]  as? CIDefaultSessionProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromRangeValueWithNumericInput(element.protocolElementId, selectedValue:selectedValue)
            
            let answerValue = CIHealthSessionElementValue(fromRangeValue: selectedValue, context: context)
            answerValue.ciSessionElement = element
            element.answeredDate = NSDate()
            
            
            if nextQuestion == nil {
                self.completeSession(session, context:context)
            }
        }
        
        return nextQuestion
    }

    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setRangeValueAndProgressforNumericQuestionInDefaultSession(element:CIDefaultSessionElement, selectedValue:AnyObject, context:NSManagedObjectContext!)  -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciDefaultSession,
            let currentProtocol = session.relatedProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromRangeValueWithNumericInput(element.protocolElementId, selectedValue:selectedValue.floatValue)
            
            let answerValue = CIDefaultSessionElementValue(fromRangeValuewithNumericInput: selectedValue , context: context)
            answerValue.ciDefaultElement = element
            element.answeredDate = NSDate()
            element.alert = currentProtocol.alertseverityfromNumericorScale(element.protocolElementId, selectedValue:selectedValue.floatValue)

            
            if nextQuestion == nil {
                self.completeDefaultHealthSession(session, context:context,relatedProtocol:currentProtocol)
            }
        }
        
        return nextQuestion
    }
    
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setRangeValueAndProgressforNumericQuestionInHealthSession(element:CIHealthSessionElement, selectedValue:AnyObject, context:NSManagedObjectContext!)  -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciSession,
            let currentProtocol = session.relatedProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromRangeValueWithNumericInput(element.protocolElementId, selectedValue:selectedValue.integerValue)
            
            let answerValue = CIHealthSessionElementValue(fromRangeValuewithNumericInput: selectedValue , context: context)
            answerValue.ciSessionElement = element
            element.answeredDate = NSDate()
            element.alert = currentProtocol.alertseverityfromNumericorScale(element.protocolElementId, selectedValue:selectedValue.integerValue)

            
            if nextQuestion == nil {
                self.completeSession(session, context:context)
            }
        }
        
        return nextQuestion
    }
    

    
    
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setRangeValueAndProgressforScaleQuestionInDefaultSession(element:CIDefaultSessionElement, selectedValue:AnyObject, context:NSManagedObjectContext!)  -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciDefaultSession,
            let currentProtocol = session.relatedProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromRangeValueWithNumericInput(element.protocolElementId, selectedValue:selectedValue.integerValue)
            
            let answerValue = CIDefaultSessionElementValue(fromRangeValue: selectedValue , context: context)
            answerValue.ciDefaultElement = element
            element.answeredDate = NSDate()
            element.alert = currentProtocol.alertseverityfromNumericorScale(element.protocolElementId, selectedValue:selectedValue.integerValue)


            if nextQuestion == nil {
                self.completeDefaultHealthSession(session, context:context,relatedProtocol:currentProtocol)
            }
        }
        
        return nextQuestion
    }
    
    
    
    /**
     Saves the selected answer and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setRangeValueAndProgressforScaleQuestionInHealthSession(element:CIHealthSessionElement, selectedValue:AnyObject, context:NSManagedObjectContext!)  -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciSession,
            let currentProtocol = session.relatedProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromRangeValueWithNumericInput(element.protocolElementId, selectedValue:selectedValue.integerValue)
            
            let answerValue = CIHealthSessionElementValue(fromRangeValue: selectedValue , context: context)
            answerValue.ciSessionElement = element
            element.answeredDate = NSDate()
            element.alert = currentProtocol.alertseverityfromNumericorScale(element.protocolElementId, selectedValue:selectedValue.integerValue)


            
            if nextQuestion == nil {
                self.completeSession(session, context:context)
            }
        }
        
        return nextQuestion
    }
    



	/**
	Saves the entered text value and loads the next question
	
	- Parameter currentQuestionId: The ID of the current question
	- Parameter selectedAnswerId: The (optional) ID of the selected Answer
	
	- Returns: the next question in the protocol (or nil if at the end)
	*/
	func setTextValueAndProgress(element:CIHealthSessionElement, enteredValue:String, context:NSManagedObjectContext!) -> CIProtocolElement? {
			
		var nextQuestion : CIProtocolElement?
	
		if let element = element.MR_inContext(context),
			let session = element.ciSession,
			let currentProtocol = session.relatedProtocol {

			nextQuestion = currentProtocol.nextQuestionFromSelection(element.protocolElementId, selectedAnswerId:nil)

			// Set Answer in local context
			let answerValue = CIHealthSessionElementValue(fromTextValue: enteredValue, context: context)
			answerValue.ciSessionElement = element
			element.answeredDate = NSDate()
			element.answeredTimeZone = NSTimeZone.localTimeZone().name
			
			if nextQuestion == nil {
				self.completeSession(session, context:context)
			}
		}
		
		return nextQuestion

	}
    
    
    /**
     Saves the entered text value and loads the next question
     
     - Parameter currentQuestionId: The ID of the current question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol (or nil if at the end)
     */
    func setTextValueAndProgressDefaultSession(element:CIDefaultSessionElement, enteredValue:String, context:NSManagedObjectContext!) -> CIProtocolElement? {
        
        var nextQuestion : CIProtocolElement?
        
        if let element = element.MR_inContext(context),
            let session = element.ciDefaultSession,
            let currentProtocol = session.relatedProtocol//session.protocols![0]  as? CIDefaultSessionProtocol
        {
            
            nextQuestion = currentProtocol.nextQuestionFromSelection(element.protocolElementId, selectedAnswerId:nil)
            
            // Set Answer in local context
            let answerValue = CIDefaultSessionElementValue(fromTextValue: enteredValue, context: context)
            answerValue.ciDefaultElement = element
            element.answeredDate = NSDate()
            
            if nextQuestion == nil {
                self.completeDefaultHealthSession(session, context:context,relatedProtocol:currentProtocol)
            }
        }
        
        return nextQuestion
        
    }


	func completeSession(session:CIHealthSession!, context: NSManagedObjectContext!) {

		if let session = session.MR_inContext(context) {
		
			// Mark as completed here, there are other ways for sessions to get submitted, but they only get completed here.
			session.completionDate = NSDate()
			session.completionTimeZone = NSTimeZone.localTimeZone().name
			
			/*
			Post the completed session and media. The operation is async, to allow the current CoreData work to be finalized first
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				self.uploadPendingHealthSessions(nil)
			}

		} else {
			CLSLogv("Inconsistent data in completeSession", getVaList([]))
		}
	}
	
    /*
     Complete the default health session
     */
    
    func completeDefaultHealthSession(session:CIDefaultSession!, context: NSManagedObjectContext!,relatedProtocol:CIDefaultSessionProtocol) {
        
        if let session = session.MR_inContext(context) {
            
            // Mark as completed here, there are other ways for sessions to get submitted, but they only get completed here.
            
            /*
             Post the completed session and media. The operation is async, to allow the current CoreData work to be finalized first
             */
            NSOperationQueue.mainQueue().addOperationWithBlock {
                self.uploadDefaultSessions(relatedProtocol,completion: nil)
            }
            
        } else {
            CLSLogv("Inconsistent data in completeSession", getVaList([]))
        }
    }

    
    
	func postSession(calId:String!, protocolId:String!, completion: ((success: Bool, error: NSError?)->Void)?) {
		
		assert(NSThread.isMainThread(), "should be main thread")
		
		guard let cId = patientDelegate?.customerId, let pId = patientDelegate?.patientId else {
		
			completion?(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "can not retrieve customer or patient identifier"]))
			return
		}

		MagicalRecord.saveWithBlock {

			(context: NSManagedObjectContext!) -> Void in
			
			guard var session = CIHealthSessionManager.sharedManager.getSessionFromCalId(calId, protocolId:protocolId, inContext:context) else {
				
				NSOperationQueue.mainQueue().addOperationWithBlock {
					
					completion?(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "can not retrieve session"]))
				}
				return
			}

			let sessionIdentifier = session.objectID
			
			session.postComplete(pId, customerId: cId) {
				
				(success, error) -> Void in
				
				if success {
				
					MagicalRecord.saveWithBlock {
						
						(context) in
						
						session = try! context.existingObjectWithID(sessionIdentifier) as! CIHealthSession
						
						if session.completionDate == nil || !session.isLast() {
							self.processIncompleteAdherence(session, patientId:pId, customerId:cId, completion: completion)
						}
						else/* if postedSession.isLast()*/ {
							self.processCompleteAdherence(session, patientId:pId, customerId:cId, completion: completion)
						}
					}
				}
				else {
					completion?(success: false, error: error)
				}
			}
		}
	}
    /*
     Posts the default Session
     */
    
    func postDefaultSession(protocolId:String!, completion: ((success: Bool, error: NSError?)->Void)?) {
        
        assert(NSThread.isMainThread(), "should be main thread")
        
        guard let cId = patientDelegate?.customerId, let pId = patientDelegate?.patientId else {
            
            completion?(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "can not retrieve customer or patient identifier"]))
            return
        }
        
        MagicalRecord.saveWithBlock {
            
            (context: NSManagedObjectContext!) -> Void in
            
            guard var session = CIHealthSessionManager.sharedManager.getDefaultSessionforSavingwithProtocol(WithPid:protocolId,inContext:context)
                
                else {
                    
                    NSOperationQueue.mainQueue().addOperationWithBlock {
                        
                        completion?(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "can not retrieve session"]))
                    }
                    return
            }
            
            let sessionIdentifier = session.objectID
            
            session.postComplete(pId, customerId: cId) {
                
                (success, error) -> Void in
                
                if success {
                    
                    MagicalRecord.saveWithBlock {
                        
                        (context) in
                        
                        session = try! context.existingObjectWithID(sessionIdentifier) as! CIDefaultSession
                        
                        if(success)
                        {
                            
                            let allelements = CIDefaultSessionElement.MR_findAllInContext(context) as! [CIDefaultSessionElement]
                            let allelementValues = CIDefaultSessionElementValue.MR_findAllInContext(context)
                                as! [CIDefaultSessionElementValue]
                            /*
                             Clean up already submited answers
                             */
                            for element in allelements{
                                context.deleteObject(element)
                            }
                            for elementvalues in allelementValues{
                                context.deleteObject(elementvalues)
                            }
                            
                            /*
                             Save the context
                             */
                            context.MR_saveToPersistentStoreAndWait()
                            
                        }
                        
                    }
                }
            }
        }
        
    }
    
    
	/**
		Builds a health session element for a question
	
		- Parameter question: the protocol question to base the element on
		- Parameter session: the health session to build the element in
	
		- Returns: CIHealthSessionElement
	*/
	func getElementForQuestion(question:CIProtocolElement, session:CIHealthSession, context: NSManagedObjectContext!) -> CIHealthSessionElement? {

		var element : CIHealthSessionElement?
		let elements = session.sessionElements
		let predicate = NSPredicate(format:"protocolElementId == %@", argumentArray:[question.identifier!])
		let hits = elements?.filteredOrderedSetUsingPredicate(predicate)
		
		if let existingElement = hits?.lastObject as! CIHealthSessionElement? {
			element = existingElement
		} else {

			if let newElement = CIHealthSessionElement(fromQuestion:question, context:context) as CIHealthSessionElement? {
				
				element = newElement
				element?.ciSession = session
				session.sessionElements?.addObject(element!)
				
				if session.startDate == nil {
					
					session.startDate = NSDate()
					session.startTimeZone = NSTimeZone.localTimeZone().name
				}
			}
		}
		
		return element
	}
    
    
    /**
     Builds a default session element for a question
     
     - Parameter question: the protocol question to base the element on
     - Parameter session: the health session to build the element in
     
     - Returns: CIDefaultSessionElement
     */
    func getElementForQuestioninDefaultSession(question:CIProtocolElement, session:CIDefaultSession, context: NSManagedObjectContext!) -> CIDefaultSessionElement? {
        
        var element : CIDefaultSessionElement?
        let elements = session.defaultSessionElements
        let predicate = NSPredicate(format:"protocolElementId == %@", argumentArray:[question.identifier!])
        let hits = elements?.filteredOrderedSetUsingPredicate(predicate)
        
        if let existingElement = hits?.lastObject as! CIDefaultSessionElement? {
            element = existingElement
        } else {
            
            if let newElement = CIDefaultSessionElement(fromQuestion:question, context:context) as CIDefaultSessionElement? {
                
                element = newElement
                element?.ciDefaultSession = session
                session.defaultSessionElements?.addObject(element!)
                
            }
        }
        
        return element
    }

	
	/**
		Finds a triggered Alert that results from selecting an answer on a question if one exists
	
		- Parameter question: The protocol question
		- Parameter selectedAnswerId: The (optional) ID of the selected Answer
	
		- Returns: the next question in the protocol
	*/
	func getAlertForSelection(questionId:String, sessionProtocol: CIHealthSessionProtocol, selectedAnswerId: String!, context: NSManagedObjectContext!) -> CIAlert? {

		let element : CIProtocolElement? = sessionProtocol.elementByProtocolElementId(questionId)
		var triggeredAlert : CIAlert?
		
		// Check for defined alerts
		if element != nil && selectedAnswerId != nil {
			
			let alerts = NSSet(set:element!.alerts!)
			let predicate = NSPredicate(format:"ANY conditions.conditionOperator == 'Equals' "
				+ "AND ANY conditions.operand == 'SelectionAnswerChoice' "
				+ "AND ANY conditions.value == %@",
				argumentArray:[selectedAnswerId])
			
			let hits = alerts.filteredSetUsingPredicate(predicate)
			if let alert = hits.first as! CIAlert? {
				triggeredAlert = alert
			}
		}
		
		return triggeredAlert
	}
	
    /**
     Finds a triggered Alert that results from selecting an answer on a question if one exists
     
     - Parameter question: The protocol question
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol
     */
    func getAlertForSelectioninDefaultSession(questionId:String, sessionProtocol: CIDefaultSessionProtocol, selectedAnswerId: String!, context: NSManagedObjectContext!) -> CIAlert? {
        
        let element : CIProtocolElement? = sessionProtocol.elementByProtocolElementId(questionId)
        var triggeredAlert : CIAlert?
        
        // Check for defined alerts
        if element != nil && selectedAnswerId != nil {
            
            let alerts = NSSet(set:element!.alerts!)
            let predicate = NSPredicate(format:"ANY conditions.conditionOperator == 'Equals' "
                + "AND ANY conditions.operand == 'SelectionAnswerChoice' "
                + "AND ANY conditions.value == %@",
                                        argumentArray:[selectedAnswerId])
            
            let hits = alerts.filteredSetUsingPredicate(predicate)
            if let alert = hits.first as! CIAlert? {
                triggeredAlert = alert
            }
        }
        
        return triggeredAlert
    }

    
	/**
		Attempts to post all pending media in a session.
	*/
	func postPendingMediaInSession(session:CIHealthSession, completion:(success: Bool, errors:[NSError]?)->Void) {
		
		assert(NSThread.isMainThread(), "should me main thread")
		
		if let elements = session.sessionElements {

			var errors :[NSError] = []
			var completedRequests = 0
			var mediaToPost: [CIAssessmentMedia] = []
			
			let serialQueue = dispatch_queue_create("com.HHSessionManager.postPendingMediaInSession.LockQueue", DISPATCH_QUEUE_SERIAL)
			
			// Regardless of success for fail, increase completed requests and append any errors to array, if final request call main completion block.
			let handleCompletedRequests = {
				
				(error: NSError?) -> Void in
				
				dispatch_sync(serialQueue) {
					
					() -> Void in
					
					if let error = error {
						errors.append(error)
					}
					
					completedRequests += 1
					
					if (completedRequests >= mediaToPost.count) {
						
						dispatch_async(dispatch_get_main_queue()) {
							completion(success: errors.count == 0, errors: errors)
						}
					}
				}
			}
			
			/*
			Iterate through items and check for media item values
			*/
			for element in elements {
			
				if let element = element as? CIHealthSessionElement,
					let media = element.assessmentMedia {
						
						if media.pendingPost!.boolValue {
							mediaToPost.append(media)
						}
				}
			}
			
			/*
			Post the media
			*/
			if mediaToPost.count > 0 {
				
				let vitalsInteractor = VitalsInteractor()
				
				for media in mediaToPost {

					vitalsInteractor.uploadAssessmentMedia(media) {
						
						(success, error) -> Void in
						handleCompletedRequests(error)
					}
				}
			}
			else {
			
				/*
				There is no media to post
				*/
				completion(success:true, errors:nil)
			}
		}
		else {
			
			/*
			No elements to post
			*/
			completion(success: true, errors: nil)
		}
	}
    
    
    
    /**
     Attempts to post all pending media in a session.
     */
    func postPendingMediaInDefaultSession(session:CIDefaultSession, completion:(success: Bool, errors:[NSError]?)->Void) {
        
        assert(NSThread.isMainThread(), "should me main thread")
        
        if let elements = session.defaultSessionElements {
            
            var errors :[NSError] = []
            var completedRequests = 0
            var mediaToPost: [CIAssessmentMedia] = []
            
            let serialQueue = dispatch_queue_create("com.HHSessionManager.postPendingMediaInSession.LockQueue", DISPATCH_QUEUE_SERIAL)
            
            // Regardless of success for fail, increase completed requests and append any errors to array, if final request call main completion block.
            let handleCompletedRequests = {
                
                (error: NSError?) -> Void in
                
                dispatch_sync(serialQueue) {
                    
                    () -> Void in
                    
                    if let error = error {
                        errors.append(error)
                    }
                    
                    completedRequests += 1
                    
                    if (completedRequests >= mediaToPost.count) {
                        
                        dispatch_async(dispatch_get_main_queue()) {
                            completion(success: errors.count == 0, errors: errors)
                        }
                    }
                }
            }
            
            /*
             Iterate through items and check for media item values
             */
            for element in elements {
                
                if let element = element as? CIDefaultSessionElement,
                    let media = element.assesmentMedia {
                    
                    if media.pendingPost!.boolValue {
                        mediaToPost.append(media)
                    }
                }
            }
            
            /*
             Post the media
             */
            if mediaToPost.count > 0 {
                
                let vitalsInteractor = VitalsInteractor()
                
                for media in mediaToPost {
                    
                    vitalsInteractor.uploadAssessmentMedia(media) {
                        
                        (success, error) -> Void in
                        handleCompletedRequests(error)
                    }
                }
            }
            else {
                
                /*
                 There is no media to post
                 */
                completion(success:true, errors:nil)
            }
        }
        else {
            
            /*
             No elements to post
             */
            completion(success: true, errors: nil)
        }
    }

	
	private func retrieveUpcomingCalendarEventOccurrencesWithCurrentDate(currentDate: NSDate, completion: (occurrences: [CalendarEventOccurrence])->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Retrieve all current and future occurrences that are executable
		*/
		persistenceManager.retrieveUpcomingOccurrencesWithCurrentDate(currentDate, sortedByKey: occurrencesSortingKey, completion: completion)
	}
	
	private class func occurrence(occurrence0: CalendarEventOccurrence, isOrderedBeforeOccurrence occurrence1: CalendarEventOccurrence) -> Bool {
		
		return !isDate(occurrence0.scheduleDate, orderedAfterDate: occurrence1.scheduleDate)
	}
	
	private class func isDate(date0: NSDate, orderedAfterDate date1: NSDate) -> Bool {
		
		return date0.compare(date1) == .OrderedDescending
	}
	
	private let occurrencesSortingKey = "scheduleDate"
	
	var patientDelegate: CIHealthSessionPatientInfoDelegate?
	
	private let isolationQueue: NSOperationQueue
	private let persistenceManager: HealthSessionPersistenceManager
	
	private let calendarEventOccurrencesQueue: NSOperationQueue = {
		
		let operationQueue = NSOperationQueue()
		operationQueue.maxConcurrentOperationCount = 1
		operationQueue.name = "calendarEventOccurrencesQueue"
		return operationQueue
	}()
}

//MARK:- Calendar Event Occurrences and Health Sessions generating/removal

extension CIHealthSessionManager {
	
	/**
	Generates upcoming event occurrences up to the specified amount (currently hardcoded inside the class, see the 'occurrencesGeneratingUpcomingAmount').
	
	- the current time is used for calculations
	- occurrences is deleted:
		- all transient from the present and future
		- additionally, in case the occurrence is detached from its event (the event is deleted): all submitted
	- no other occurrences are deleted, because their either require submission (contain user's data or missed) or are needed for further occurrences calculations (submitted occurrences attached to an event)
	- occurrences (re-)generated according current recurrence rules, up to the specified upcoming amount
	- in the process of (re-)generating it's only possible to create non-past occurrences which are not exist yet for their corresponding events. Two occurrences are unique and compared by their scheduleDate
	- when an occurrence is created, it copies all required information from its event, including protocols; ie the occurrence becomes independent
	
	Returns ALL the upcoming occurrences, both existing and those that have just been generated
	*/
	func updateCalendarEventOccurrences(completion: (upcomingOccurrences: [CICalendarEventOccurrence])->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let isolatedClosure = {
			
			(operationCompletion: Void->Void) in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			self.unsafeUpdateCalendarEventOccurrences {
				
				(upcomingOccurrences) in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				completion(upcomingOccurrences: upcomingOccurrences)
				operationCompletion()
			}
		}
		
		let operation = CIAsyncronousOperation(closure: isolatedClosure)
		operation.name = "Updating Calendar Event Occurrences"
		isolationQueue.addOperation(operation)
	}
    
    
    /*
     Retrieve all the default sessions. Fill up the data model. Fill up the CIsesssion manager
    */
    
    func updatealldefaultsessions(){
        
        self.persistenceManager.retrieveDefaultSessions{
        
            (events:[DefaultHealthSession]) in

            /*
            Add the default session occurances into CIHealthSession
            */
            
            self.persistenceManager.addDefaulthHealthSessionsOccurances(events, completion: {
            
                assert(NSThread.isMainThread(), "must be the main thread")
                
                self.persistenceManager.fetchDefaultSession{
                
                    (defaultSessionEvents:[CIDefaultSession]) in

                    /*
                     Upcoming occurrences have potentially been changed, so update notifications either
                     */
             //       self.updateNotificationsForDefaultSession(events)
                    
                }
            
            });
        
        }
        
    }
	
	/**
	This must be refactored ASAP
	*/
	func unsafeUpdateCalendarEventOccurrences(completion: (upcomingOccurrences: [CICalendarEventOccurrence])->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Retrieve the current date
		*/
		let now = NSDate()
		
		/*
		Get rid of odd occurrences
		*/
		self.cleanupOccurrencesWithCurrentDate(now) {
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			/*
			(Re-)generate occurrences
			*/
			let upcomingAmount = self.dynamicType.occurrencesGeneratingUpcomingAmount
			self.generateOccurrencesUpToUpcomingAmount(upcomingAmount, withCurrentDate: now) {
				
				(upcomingOccurrences: [CalendarEventOccurrence]) in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				/*
				Refactoring is needed - we shouldn't mess with persistency here
				*/
				let predicate = NSPredicate(format: "identifier IN %@", upcomingOccurrences.map{$0.identifier})
				let persistentOccurrences = CICalendarEventOccurrence.MR_findAllSortedBy(self.occurrencesSortingKey, ascending: true, withPredicate: predicate) as! [CICalendarEventOccurrence]
				
				/*
				Upcoming occurrences have potentially been changed, so update notifications either
				*/
				self.updateNotificationsForUpcomingOccurrences(persistentOccurrences)
				
				completion(upcomingOccurrences: persistentOccurrences)
			}
		}
	}
	
	private func cleanupOccurrencesWithCurrentDate(currentDate: NSDate, completion: Void->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Retrieve all occurrences. Refactor this call...
		*/
		persistenceManager.deleteTransientNonPastAndSubmittedOrphanOccurrencesWithCurrentDate(currentDate, completion: completion)
	}
	
	private func generateOccurrencesUpToUpcomingAmount(upcomingAmount: Int, withCurrentDate currentDate: NSDate, completion: (upcomingOccurrences: [CalendarEventOccurrence])->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		retrieveUpcomingCalendarEventOccurrencesWithCurrentDate(currentDate) {
			
			(occurrences: [CalendarEventOccurrence]) in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			let generateCount = upcomingAmount - occurrences.count
			if generateCount <= 0 {
				
				/*
				We don't have to generate more occurrences than we already have
				*/
				completion(upcomingOccurrences: occurrences)
			}
			else {
				
				/*
				We need to generate some more occurrences.
				Retrieve all events with their occurrences that are currently in the system
				*/
				self.persistenceManager.retrieveAllEvents {
					
					(events: [CalendarEvent]) in
					
					assert(NSThread.isMainThread(), "must be the main thread")
					
					/*
					(Re-)generate occurrence for all the events
					*/
					self.generateOccurrencesOfEvents(events, withCount: generateCount, currentDate: currentDate) {
						
						(eventsContainGeneratedOccurrences: [CalendarEvent]) in
						
						assert(NSThread.isMainThread(), "must be the main thread")
						
						/*
						Persist the newly generated occurrences
						*/
						self.persistenceManager.addOccurrencesForEvents(eventsContainGeneratedOccurrences) {
							
							assert(NSThread.isMainThread(), "must be the main thread")
						
							/*
							Merge occurrences that we had with the newly generated. Order is important
							*/
							let generatedOccurrences = eventsContainGeneratedOccurrences.flatMap {$0.occurrences}
							let resultingOccurrences = (occurrences + generatedOccurrences).sort {
								return CIHealthSessionManager.occurrence($0, isOrderedBeforeOccurrence: $1)
							}
							
							completion(upcomingOccurrences: resultingOccurrences)
						}
					}
				}
			}
		}
	}

	private func generateOccurrencesOfEvents(events: [CalendarEvent], withCount count: Int, currentDate: NSDate, completion: (eventsContainGeneratedOccurrences: [CalendarEvent])->Void) {

		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		The "completion" receives an array of events which contain all and only the generated occurrences
		*/
		guard events.count > 0 && count > 0 else {
			completion(eventsContainGeneratedOccurrences: [])
			return
		}

		/*
		All calculations are going to be performed on a separated background queue
		*/
		calendarEventOccurrencesQueue.addOperationWithBlock {
			
			/*
			We are going to generate the specified number of occurrences which are due on or after the specified date
			*/
			var occurrencesWithEvents: [(CalendarEventOccurrence, CalendarEvent)] = []
			let calendar = NSCalendar.currentCalendar()
			
			for event in events {
				
				/*
				Calculate the event occurrences
				*/
				let occurrences = self.calculateOccurrencesOfEvent(event, withRecurrenceCount: count, fromDate: currentDate, recurrenceCalendar: calendar)

				let occurrencesWithEvent = occurrences.map {($0, event)}
				occurrencesWithEvents += occurrencesWithEvent
			}
			
			/*
			All calendar events are processed. Sort it
			*/
			occurrencesWithEvents.sortInPlace {CIHealthSessionManager.occurrence($0.0, isOrderedBeforeOccurrence: $1.0)}
			
			/*
			Filter out redundant occurrences and transform the result
			*/
			let groupedOccurrences = occurrencesWithEvents.prefix(count).groupBy {
				
				let event0 = $0.0.1
				let event1 = $0.1.1
				let sameEvent = event0.identifier == event1.identifier
				return sameEvent
			}
			
			/*
			Create events array with the new occurrences only
			*/
			let newEvents: [CalendarEvent] = groupedOccurrences.map {

				(occurrencesGroup: [(CalendarEventOccurrence, CalendarEvent)]) in
				
				let oldEvent = occurrencesGroup.first!.1
				let occurrences = occurrencesGroup.map {$0.0}
				
				let newEvent = CalendarEvent(event: oldEvent, occurrences: occurrences)
				return newEvent
			}
			
			/*
			Finalize the occurrences calculation operation
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion(eventsContainGeneratedOccurrences: newEvents)
			}
		}
	}
	
	private func calculateOccurrencesOfEvent(event: CalendarEvent, withRecurrenceCount recurrenceCount: Int, fromDate currentDate: NSDate, recurrenceCalendar: NSCalendar) -> [CalendarEventOccurrence] {

		assert(NSOperationQueue.currentQueue() == self.calendarEventOccurrencesQueue, "wrong operation queue")

		var occurrences: [CalendarEventOccurrence] = []
		
		if event.recurrenceRules.count == 0 {
			
			/*
			The event isn't recurrent - calculate a single occurrence, if it hasn't been generated yet
			*/
			if let singleOccurrence = calculateSingleOccurrenceOfEvent(event, startingFromDate: currentDate) {
				
				occurrences.append(singleOccurrence)
			}
		}
		else {
			
			/*
			The event is recurrent
			*/
			let occurrencesByRules = calculateRecurrentOccurrencesOfEvent(event, withCount: recurrenceCount, fromDate: currentDate, calendar: recurrenceCalendar)
			occurrences += occurrencesByRules
		}
		
		return occurrences
	}
	
	private func calculateSingleOccurrenceOfEvent(event: CalendarEvent, startingFromDate currentDate: NSDate) -> CalendarEventOccurrence? {
		
		assert(NSOperationQueue.currentQueue() == self.calendarEventOccurrencesQueue, "wrong operation queue")
		
		guard let scheduleDate = event.scheduleDate else {
			preconditionFailure("Invalid event: schedule date must be set for non-recurrent events")
		}
		
		let existingOccurrences = event.occurrences.count
		guard existingOccurrences == 0 else {
			return nil//the (only possible) occurrence has already been created
		}

		/*
		Expiraton check
		*/
		var expirationDate: NSDate?
		let expired = checkExpirationForOccurrenceWithScheduleDate(scheduleDate, currentDate: currentDate, ofEvent: event, expirationDate: &expirationDate)
		guard !expired else {
			return nil//we do not generate occurrences that are expired
		}
		
		/*
		Create the occurrence
		*/
		let occurrence = CalendarEventOccurrence(scheduleDate: scheduleDate, scheduleTimeZone: event.scheduleTimeZone, expirationDate: expirationDate, name: event.name)
		
		return occurrence
	}

	private func calculateRecurrentOccurrencesOfEvent(event: CalendarEvent, withCount count: Int, fromDate currentDate: NSDate, calendar: NSCalendar) -> [CalendarEventOccurrence] {

		assert(NSOperationQueue.currentQueue() == self.calendarEventOccurrencesQueue, "wrong operation queue")
		assert(count > 0, "invalid occurrences count")
		assert(event.recurrenceRules.count > 0, "there're no recurrence rules")
		
		var allOccurrenceDates: [(scheduleDate: NSDate, expirationDate: NSDate?)] = []
		let timeZone = NSTimeZone(name: event.scheduleTimeZone) ?? NSTimeZone.localTimeZone()
		calendar.timeZone = timeZone
		
		/*
		Go trough all the rules and generate "count" occurrence dates for each (or maximum supported)
		*/
		for rule in event.recurrenceRules {

			let ruleOccurrenceDates = calculateRecurrentOccurrencesOfEvent(event, withRecurrenceRule: rule, count: count, fromDate: currentDate, calendar: calendar)
			allOccurrenceDates += ruleOccurrenceDates
		}
		
		/*
		Sort and filter out exceeding occurrence dates
		*/
		allOccurrenceDates.sortInPlace {!CIHealthSessionManager.isDate($0.scheduleDate, orderedAfterDate: $1.scheduleDate)}
		let occurrenceDates = allOccurrenceDates.prefix(count)
		
		/*
		Create occurrences based on dates
		*/
		let occurrences = occurrenceDates.map {CalendarEventOccurrence(scheduleDate:$0.scheduleDate, scheduleTimeZone: event.scheduleTimeZone, expirationDate: $0.expirationDate, name: event.name)}
		
		return occurrences
	}
	
	private func calculateRecurrentOccurrencesOfEvent(event: CalendarEvent, withRecurrenceRule rule: RecurrenceRule, count: Int, fromDate currentDate: NSDate, calendar: NSCalendar) -> [(scheduleDate: NSDate, expirationDate: NSDate?)] {
		
		var occurrenceDatePairs: [(scheduleDate: NSDate, expirationDate: NSDate?)] = []

		var initial = true
		var scheduleDate = rule.startDate
		
		while let newScheduleDate = calculateNextScheduleDateWithRecurrenceRule(rule, referenceDate: scheduleDate, initialDate: initial, calendar: calendar) {

			scheduleDate = newScheduleDate
			initial = false
			
			/*
			Existing occurrences check
			*/
			let existingOccurrenceIndex = event.occurrences.indexOf {$0.scheduleDate.isEqualToDate(scheduleDate)}
			if let _ = existingOccurrenceIndex {
				continue//the occurrence already exists
			}
			
			/*
			Expiration check
			*/
			var expirationDate: NSDate?
			let expired = checkExpirationForOccurrenceWithScheduleDate(scheduleDate, currentDate: currentDate, ofEvent: event, expirationDate: &expirationDate)
			if expired {
				continue//the occurrence is already expired
			}
			
			/*
			Create the occurrence (a dates pair)
			*/
			let occurrence = (scheduleDate, expirationDate)
			occurrenceDatePairs.append(occurrence)
			
			if occurrenceDatePairs.count >= count {
				break
			}
		}
		
		return occurrenceDatePairs
	}
	
	private func calculateNextScheduleDateWithRecurrenceRule(rule: RecurrenceRule, referenceDate: NSDate, initialDate: Bool, calendar: NSCalendar) -> NSDate? {
		
		var nextScheduleDate: NSDate?
		
		/*
		Try to calculate the next schedule date. First perform an inclusive check, if the date being calculated is the initial one (ie, check the reference date itself)
		*/
		if initialDate {

			nextScheduleDate = calculateNextScheduleDateWithRecurrenceRule(rule, inclusiveReferenceDate: referenceDate, calendar: calendar)
		}
		
		guard nextScheduleDate == nil else {
			
			/*
			The calculation is finished
			*/
			return nextScheduleDate
		}

		/*
		We still haven't been able to calculate the date. Perform non-inclusive calculation
		*/
		let subsequentDatesInterval: Int = initialDate ? 1 : rule.interval//we use the rule.interval only in case this calculation is not the initial one; otherwise the minimal possible interval is used
		nextScheduleDate = calculateNextScheduleDateWithRecurrenceRule(rule, nonInclusiveReferenceDate: referenceDate, interval: subsequentDatesInterval, calendar: calendar)
		
		return nextScheduleDate
	}
	
	/*
	Performs an inclusive check
	*/
	private func calculateNextScheduleDateWithRecurrenceRule(rule: RecurrenceRule, inclusiveReferenceDate referenceDate: NSDate, calendar: NSCalendar) -> NSDate? {
		
		var nextScheduleDate: NSDate?
		
		switch(rule.frequency) {
			
		case .Daily:
			nextScheduleDate = referenceDate
			
		case .Weekly:
			
			let referenceWeekday = calendar.component(.Weekday, fromDate: referenceDate)
			if rule.weekdays.contains(referenceWeekday) {
				nextScheduleDate = referenceDate
			}
			
		case .Monthly:
			
			let referenceMonthday = calendar.component(.Day, fromDate: referenceDate)
			if rule.monthdays.contains(referenceMonthday) {
				nextScheduleDate = referenceDate
			}
		}
		
		return nextScheduleDate
	}

	/*
	Performs a non-inclusive check
	*/
	private func calculateNextScheduleDateWithRecurrenceRule(rule: RecurrenceRule, nonInclusiveReferenceDate referenceDate: NSDate, interval: Int, calendar: NSCalendar) -> NSDate? {
		
		var nextScheduleDate: NSDate?
		let frequency = rule.frequency

		if frequency == .Daily {
			
			/*
			Just add the amount of days specified in 'interval'
			*/
			let offsetComponents = NSDateComponents()
			offsetComponents.day = interval
			nextScheduleDate = calendar.dateByAddingComponents(offsetComponents, toDate: referenceDate, options: [])

			nextScheduleDate = checkOutrangingForScheduleDate(nextScheduleDate, endDate: rule.endDate)
		}
		else {
			
			/*
			Weekly and Monthly recurrences. We need to consider both 'interval' and 'weekdays'/'monthdays' here
			*/
			var nextDates: [NSDate] = []
			
			if frequency == .Weekly {
				
				nextDates = rule.weekdays.flatMap {
					
					let weekday = $0
					return nextScheduleDateAfterDate(referenceDate, withFrequency: frequency, value: weekday, withInterval: interval, endDate: rule.endDate, calendar: calendar)
				}
			}
			else/*.Monthly*/ {
				
				nextDates = rule.monthdays.flatMap {
					
					let day = $0
					return nextScheduleDateAfterDate(referenceDate, withFrequency: frequency, value: day, withInterval: interval, endDate: rule.endDate, calendar: calendar)
				}
			}
			
			nextScheduleDate = nextDates.minElement {
				
				let orderedBefore = !CIHealthSessionManager.isDate($0, orderedAfterDate: $1)
				return orderedBefore
			}
		}
		
		return nextScheduleDate
	}
	
	private func nextScheduleDateAfterDate(referenceDate: NSDate, withFrequency frequency: RecurrenceRule.Frequency, value: Int, withInterval interval: Int, endDate: NSDate?, calendar: NSCalendar) -> NSDate? {
		
		assert(frequency == .Weekly || frequency == .Monthly, "invalid frequency value")

		/*
		These components are going to be reset during calculations below, so we need to preserve them in order to be able to restore later
		*/
		let preservedLowerComponents = calendar.components([.Hour, .Minute, .Second], fromDate: referenceDate)
		
		let components = NSDateComponents()
		var highestUnit: NSCalendarUnit!
		var highestUnitKey: String!
		
		if frequency == .Weekly {

			components.weekday = value
			highestUnit = .WeekOfMonth
			highestUnitKey = "weekOfMonth"
		}
		else {

			components.day = value
			highestUnit = .Month
			highestUnitKey = "month"
		}

		var initialHightestUnitStartDateOrNil: NSDate?
		guard calendar.rangeOfUnit(highestUnit, startDate: &initialHightestUnitStartDateOrNil, interval: nil, forDate: referenceDate), let initialHightestUnitStartDate = initialHightestUnitStartDateOrNil else {
			
			/*
			Start date of the highest unit of the reference date can not be determined. Further calculations are impossible
			*/
			return nil
		}
		
		var nextScheduleDate: NSDate?

		/*
		Enumerate next schedule dates until the appropriate one is found (see below)
		*/
		calendar.enumerateDatesStartingAfterDate(referenceDate, matchingComponents: components, options: .MatchStrictly) {
			
			(scheduleDate: NSDate?, exactMatch: Bool, stop: UnsafeMutablePointer<ObjCBool>) in
			
			nextScheduleDate = scheduleDate
			
			/*
			Check if we have the date calculated successfully
			*/
			guard let validScheduleDate = nextScheduleDate where exactMatch else {
				
				stop.memory = true
				return
			}

			nextScheduleDate = calendar.dateByAddingComponents(preservedLowerComponents, toDate: validScheduleDate, options: .MatchStrictly)
			guard let preciseScheduleDate = nextScheduleDate else {
				
				stop.memory = true
				return
			}
			
			/*
			Check for the date existence and for the outranging case
			*/
			nextScheduleDate = self.checkOutrangingForScheduleDate(preciseScheduleDate, endDate: endDate)
			guard let calculatedScheduleDate = nextScheduleDate else {
				
				stop.memory = true
				return
			}

			/*
			We've found some schedule date that match our template. Check if it's from the same "higher unit" (eg week or month). If it is then finish calculation. Otherwise check if we've passed the 'interval' offset of higher units from our initial one
			*/
			var highestUnitStartDateOrNil: NSDate?
			guard calendar.rangeOfUnit(highestUnit, startDate: &highestUnitStartDateOrNil, interval: nil, forDate: calculatedScheduleDate), let highestUnitStartDate = highestUnitStartDateOrNil else {
				
				stop.memory = true
				return
			}
			
			let componentsOffset = calendar.components(highestUnit, fromDate: initialHightestUnitStartDate, toDate: highestUnitStartDate, options: .MatchStrictly)
			let highestUnitValueOffset = (componentsOffset.valueForKey(highestUnitKey) as! NSNumber).integerValue
			
			if highestUnitValueOffset == 0 {
				
				/*
				The highest unit hasn't changed - we've found the next schedule date
				*/
				stop.memory = true
				return
			}
			
			/*
			Continue re-calculations until the "current interval" is less than "interval"
			*/
			let currentInterval = highestUnitValueOffset
			if currentInterval >= interval {
				
				stop.memory = true
				return
			}
		}
		
		

		return nextScheduleDate
	}
	
	/*
	Returns the "scheduleDate" itself or nil in case of outrange case
	*/
	private func checkOutrangingForScheduleDate(scheduleDate: NSDate?, endDate: NSDate?) -> NSDate? {
		
		guard let scheduleDate = scheduleDate else {
			return nil
		}
		
		/*
		Check is the calculated date is still inside the range of the rule
		*/
		var outranged = false
		if let endDate = endDate {
			outranged = CIHealthSessionManager.isDate(scheduleDate, orderedAfterDate: endDate)
		}
		
		return outranged ? nil : scheduleDate
	}

	/*
	Returns true in case of expiration
	*/
	private func checkExpirationForOccurrenceWithScheduleDate(scheduleDate: NSDate, currentDate: NSDate, ofEvent event: CalendarEvent, inout expirationDate: NSDate?) -> Bool {

		expirationDate = calculateExpirationDateForOccurrenceWithScheduleDate(scheduleDate, ofEvent: event)
		
		var expired: Bool!
		if let expirationDate = expirationDate {
			expired = expirationDate.compare(currentDate) != .OrderedDescending
		}
		else {
			expired = false
		}
		
		return expired
	}
	
	private func calculateExpirationDateForOccurrenceWithScheduleDate(scheduleDate: NSDate, ofEvent event: CalendarEvent) -> NSDate? {
		
		var expirationDate: NSDate?
		
		if let expirationMinutes = event.expirationMinutes {
			let expirationSeconds = NSTimeInterval(expirationMinutes) * 60.0
			expirationDate = NSDate(timeInterval: expirationSeconds, sinceDate: scheduleDate)
		}
        else
        {
            let expirationRules = event.recurrenceRules
            let expirationInterval = expirationRules.first?.interval
            let frequency = expirationRules.first?.frequency
         
            if expirationRules.count == 0 {
                expirationDate = nil
                return expirationDate
            }
            switch frequency!
            {
            case .Monthly:
                let currentscheduledDate = scheduleDate
                let repeatMonths = expirationRules.first?.interval
                let dateForcalculation = NSCalendar.currentCalendar().dateByAddingUnit(.Month, value: repeatMonths!, toDate: currentscheduledDate, options: [])
                let offsetcomponents = NSDateComponents()
                offsetcomponents.minute = -1
                expirationDate = NSCalendar.currentCalendar().dateByAddingComponents(offsetcomponents, toDate: dateForcalculation!, options: [])
                print(expirationDate)
                
            case .Weekly:
                let currentscheduledDate = scheduleDate
                let weekdays = expirationRules.first?.interval
                let dateForcalculation = NSCalendar.currentCalendar().dateByAddingUnit(.Day, value: weekdays! * 7, toDate: currentscheduledDate, options: [])
                let offsetcomponents = NSDateComponents()
                offsetcomponents.minute = -1
                expirationDate = NSCalendar.currentCalendar().dateByAddingComponents(offsetcomponents, toDate: dateForcalculation!, options: [])
                print(expirationDate)
                
            case .Daily:
                let currentscheduledDate = scheduleDate
                let dateForcalculation = NSCalendar.currentCalendar().dateByAddingUnit(.Day, value: expirationInterval!, toDate: currentscheduledDate, options: [])
                let offsetcomponents = NSDateComponents()
                offsetcomponents.minute = -1
                expirationDate = NSCalendar.currentCalendar().dateByAddingComponents(offsetcomponents, toDate: dateForcalculation!, options: [])
                print(expirationDate)
                
            }
        }
		
		return expirationDate
	}
	
	static private let occurrencesGeneratingUpcomingAmount = 5
}
