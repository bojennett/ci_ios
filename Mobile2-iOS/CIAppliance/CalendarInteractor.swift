//
//  CalendarInteractor.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/27/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CalendarInteractor: NSObject {
	
	init(persistenceBackgroundProcessingQueue aPersistenceBackgroundProcessingQueue: NSOperationQueue) {
		
		persistenceBackgroundProcessingQueue = aPersistenceBackgroundProcessingQueue
		super.init()
	}
	
	/**
	Retrieves the latest calendar from the back-end, updates the local database
	
	- an event may be changed entirely during the update (protocols, recurrence rules, etc)
	- an event is deleted if during the update it wasn't returned by the server
	*/
	func retrieveAndUpdateCalendar(completion: (calendarChanged: Bool)->Void) -> Void {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
        let customerIdentifier = CIHealthHarmonyPatientInfoDelegate.sharedDelegate.customerId
		let patientIdentifier = CIHealthHarmonyPatientInfoDelegate.sharedDelegate.patientId
		
        /*
		Get the data from network
		*/
        networkManager.retrieveCalendarForCustomer(customerIdentifier, patient: patientIdentifier!, success: {
			
			(calendarEventsWithProtocols: [(event: CalendarEvent, protocols: [String])]) -> Void in
		
			assert(NSThread.isMainThread(), "must be the main thread")
			
			/*
			We've retrieved patient's calendar from network. Now update local database
			*/
			self.updateCalendarWithEvents(calendarEventsWithProtocols) {
				
				(eventsChanged: Bool, updatingProtocols: [String]) in
				
				assert(NSThread.isMainThread(), "must be the main thread")

				/*
				Retrieve and update protocols of the updated calendar events
				*/
				self.retrieveAndUpdateProtocols(updatingProtocols, customer: customerIdentifier) {

					(protocolsChanged: Bool) in
					
					assert(NSThread.isMainThread(), "must be the main thread")
					
					let changed = eventsChanged || protocolsChanged
					completion(calendarChanged: changed)
				}
			}
        }, failure: {
			
			error -> Void in
			
			/*
			An error occured during the API call
			*/
			assert(NSThread.isMainThread(), "updateCalendar: wrong operation queue")
			
			print(error)
			completion(calendarChanged: false)
		})
        
        
        
    }
    
    // Default Health Session
    func RetrieveDefaultHealthSession(completion:(hasDefaultSession:Bool)->Void) -> Void {
        
        let customerIdentifier = CIHealthHarmonyPatientInfoDelegate.sharedDelegate.customerId
        let patientIdentifier = CIHealthHarmonyPatientInfoDelegate.sharedDelegate.patientId
        
        /*
         Get the data from network
         */
        
        networkManager.retrieveDefaultSessionforCustomer(customerIdentifier, patient: patientIdentifier!, success:
        {
            
            (DefaultSessionWithProtocol: [(event: DefaultHealthSession, protocols: [String])]) -> Void in
            
            assert(NSThread.isMainThread(), "must be the main thread")
            
            self.updateDefaultHealthSession(DefaultSessionWithProtocol, completion:{
                (eventsChanged: Bool, updatingProtocols: [String]) in
                
                assert(NSThread.isMainThread(), "must be the main thread")
                
                /*
                 Retrieve and update protocols of the updated calendar events
                 */
                self.retrieveAndUpdateProtocolsforDefaultSession(updatingProtocols, customer: customerIdentifier) {
                    (protocolsChanged: Bool) in
                    
                    assert(NSThread.isMainThread(), "must be the main thread")
                    
                    let changed = eventsChanged || protocolsChanged
                    completion(hasDefaultSession: changed)
                }
            })
            
          },
            failure: {
                
                error -> Void in
                /*
                 An error occured during the API call
                 */
                assert(NSThread.isMainThread(), "updateCalendar: wrong operation queue")
                
                print(error)
                completion(hasDefaultSession: false)
        })

    }
    
    private func updateDefaultHealthSession(ScheduledDefaultSession:[(event: DefaultHealthSession, protocols:[String])],completion:(eventsChanged: Bool, updatingProtocols:[String])->Void)
    {
        
        persistenceManager.updateDefaultSessions(ScheduledDefaultSession, withOperationQueue: persistenceBackgroundProcessingQueue, completion: {
        
            (changed: Bool) in
            
            assert(NSThread.isMainThread(), "must be the main thread")
            
            let updatingProtocols: [String] = ScheduledDefaultSession.flatMap {$0.protocols}
            
            completion(eventsChanged: changed, updatingProtocols: updatingProtocols)

        
        })
    }
    
    
    
	
	private func updateCalendarWithEvents(upcomingCalendarEvents: [(event: CalendarEvent, protocols: [String])], completion:(eventsChanged: Bool, updatingProtocols: [String])->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Update events
		*/
		persistenceManager.updateCalendarEvents(upcomingCalendarEvents, withOperationQueue: persistenceBackgroundProcessingQueue) {
			
			(changed: Bool) in
			
			assert(NSThread.isMainThread(), "must be the main thread")

			/*
			Retrieve all the events we currently have
			*/
			self.persistenceManager.fetchCalendarEventIdentifiersWithOperationQueue(self.persistenceBackgroundProcessingQueue) {
				(currentCalendarEventIdentifiers) in
				
				/*
				Delete events that haven't been received from the server
				*/
				let upcomingCalendarEventIdentifiers = upcomingCalendarEvents.map {$0.event.identifier}
				let deletingCalendarEventIdentifiers = currentCalendarEventIdentifiers.filter {!upcomingCalendarEventIdentifiers.contains($0)}
				
				self.persistenceManager.deleteCalendarEventsWithIdentifiers(deletingCalendarEventIdentifiers, operationQueue: self.persistenceBackgroundProcessingQueue) {
					
					(deleted: Bool) in
					
					assert(NSThread.isMainThread(), "must be the main thread")
					 
					let eventsChanged = changed || deleted
					let updatingProtocols: [String] = upcomingCalendarEvents.flatMap {$0.protocols}
					
					completion(eventsChanged: eventsChanged, updatingProtocols: updatingProtocols)
				}
			}
		}
	}
	
	private func retrieveAndUpdateProtocols(protocolIdentifiers: [String], customer: Int, completion: (protocolsChanged: Bool)->Void) {
		
		assert(NSThread.isMainThread(), "must be the main thread")

		/*
		Syncronous fetch protocols' existent etags
		*/
		var protocolsWithETags: [(identifier: String, eTag: String?)] = []

		persistenceManager.fetchETagsForProtocols(protocolIdentifiers, withOperationQueue: persistenceBackgroundProcessingQueue) {
			
			result in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			protocolsWithETags = result
			
			/*
			Retrieve the protocols
			*/
			self.networkManager.retrieveProtocols(protocolsWithETags, forCustomer: customer) {
				
				(protocols) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				//Save all protocols on background thread
				self.persistenceManager.updateProtocols(protocols, withOperationQueue: self.persistenceBackgroundProcessingQueue) {
					
					(changed: Bool) in
					
					assert(NSThread.isMainThread(), "must be the main thread")
					
					completion(protocolsChanged: changed)
				}
			}
		}
    }
    
    
    private func retrieveAndUpdateProtocolsforDefaultSession(protocolIdentifiers: [String], customer: Int, completion: (protocolsChanged: Bool)->Void) {
        
        assert(NSThread.isMainThread(), "must be the main thread")
        
        /*
         Syncronous fetch protocols' existent etags
         */
        var protocolsWithETags:[(identifier: String, eTag: String?)] = []
        
        persistenceManager.fetchETagsForDefaultSessionProtocols(protocolIdentifiers, withOperationQueue: persistenceBackgroundProcessingQueue) {
            
            result in
            
            assert(NSThread.isMainThread(), "must be the main thread")
            
            protocolsWithETags = result
            
            /*
             Retrieve the protocols
             */
            self.networkManager.retrieveProtocols(protocolsWithETags, forCustomer: customer) {
                
                (protocols) -> Void in
                
                assert(NSThread.isMainThread(), "must be the main thread")
                
                //Save all protocols on background thread
                if (protocols.count > 0)
                {
                    self.persistenceManager.updateDefaultSessionProtocols(protocols, withOperationQueue: self.persistenceBackgroundProcessingQueue) {
                        
                        (changed: Bool) in
                        
                        assert(NSThread.isMainThread(), "must be the main thread")
                        
                        completion(protocolsChanged: changed)
                    }

                }
                else{
                    completion(protocolsChanged: false)
                }
            }
        }
    }

	
    private let networkManager = CalendarNetworkManager()
    private let persistenceManager = CalendarPersistenceManager()
    private let keychain = Keychain()
	private let persistenceBackgroundProcessingQueue: NSOperationQueue
}
