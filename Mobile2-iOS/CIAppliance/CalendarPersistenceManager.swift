//
//  CalendarPersistenceManager.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/27/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


class CalendarPersistenceManager: NSObject {
	
	func updateCalendarEvents(calendarEventsWithProtocols: [(event: CalendarEvent, protocols: [String])], withOperationQueue operationQueue: NSOperationQueue, completion: (changed: Bool)->Void) {
		
		/*
		Initialize the work
		*/
		let update = {
			
			(context: NSManagedObjectContext) in
			
			var changed = false
			
			for calendarEventWithProtocols in calendarEventsWithProtocols {
				
				let calendarEvent = calendarEventWithProtocols.event
				/*
				Update the persistent event
				*/
				let persistentCalendarEvent = CICalendarEvent.MR_findFirstOrCreateByAttribute("identifier", withValue: calendarEvent.identifier, inContext: context)
				
				calendarEvent.setupPersistentCalendarEvent(persistentCalendarEvent)
				/*
				Re-create the Recurrence Rules
				*/
				(persistentCalendarEvent.recurrenceRules!.allObjects as! [CIRecurrenceRule]).forEach {
					$0.MR_deleteEntityInContext(context)
				}
				persistentCalendarEvent.recurrenceRules = NSSet()
				
				for recurrenceRule in calendarEvent.recurrenceRules {
					
					let persistentRecurrenceRule = CIRecurrenceRule.MR_createEntityInContext(context)
					
					recurrenceRule.setupPersistentRecurrenceRule(persistentRecurrenceRule!)
					persistentRecurrenceRule!.calendarEvent = persistentCalendarEvent
				}

				/*
				Insert and delete Protocols according the new protocols identifiers chain. The order is important
				*/
				var persistentProtocols = persistentCalendarEvent.protocols?.array as? [CICalendarEventProtocol] ?? []
                
				let protocolIdentifiers = calendarEventWithProtocols.protocols
				
				/*
				- delete protocols that are not present anymore
				*/
				persistentProtocols = persistentProtocols.filter {
					
					let persistentProtocol = $0
					
					var valid = false
					if let identifier = persistentProtocol.identifier {
						valid = protocolIdentifiers.contains(identifier)
					}
					
					if !valid {
						persistentProtocol.MR_deleteEntityInContext(context)
					}
					
					return valid
				}
				
				/*
				- create any new protocols
				*/
				let persistentProtocolIdentifiers = persistentProtocols.map {$0.identifier!}
				
				protocolIdentifiers.forEach {
					
					let identifier = $0
					
					if !persistentProtocolIdentifiers.contains(identifier) {
						
						let persistentProtocol = CICalendarEventProtocol.MR_createEntityInContext(context)
						persistentProtocol!.identifier = identifier
                        
						persistentProtocols.append(persistentProtocol!)
					}
				}
				
				/*
				- now persistent protocols are up-to-date, sort them
				*/
				persistentProtocols = persistentProtocols.sort {
					
					let protocol0 = $0
					let protocol1 = $1
					
					let index0 = protocolIdentifiers.indexOf(protocol0.identifier!)!
					let index1 = protocolIdentifiers.indexOf(protocol1.identifier!)!
					
					return index0 < index1
				}
				
				/*
				- setup the new persistent protocols
				*/
                
                print("persistant protcols  \(persistentProtocols)")
				persistentCalendarEvent.protocols = NSOrderedSet(array: persistentProtocols)
			}
			
			/*
			Ananyse the changes
			*/
			changed = self.hasChangesInContext(context)
			
			/*
			Save the context
			*/
			context.MR_saveToPersistentStoreAndWait()
			
			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
                completion(changed: changed)
			}
		}
		
		/*
		Perform operation
		*/
		let operation = CIPersistenceOperation(update)
		operation.name = "updateCalendarEvents"
		operationQueue.addOperation(operation)
	}
    
    func updateDefaultSessions(DefaultSessionWithProtocols: [(event: DefaultHealthSession, protocols: [String])], withOperationQueue operationQueue: NSOperationQueue, completion: (changed: Bool)->Void)
    {
        /*
         Initialize the work
         */
        let update = {
            
            (context: NSManagedObjectContext) in
            
            var changed = false
            
            for defaultsession in DefaultSessionWithProtocols
            {
                
                let defaulthealthSession = defaultsession.event
                /*
                 Best place to check if it is a new default Session or existing one
                 */
                let allDefaultS = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
                let allDefaultSessionProtocols = CIDefaultSessionProtocol.MR_findAllInContext(context) as! [CIDefaultSessionProtocol]
                let allDefaultSessions = allDefaultS.filter{
                    $0.protocols!.count > 0
                }
                let duplicate = allDefaultSessions.filter{$0.identifier == defaulthealthSession.defaultSessionId}
                let Namechanged = duplicate.filter{$0.name == defaulthealthSession.sessionName}
                let alldefaultProtocols = allDefaultSessions.map{$0.protocols!.array as![CIDefaultSessionProtocol]}
                
                //New logic to determine changes in protocols
                var changedProtocols = ""
                let Downloadedprotcols = defaultsession.protocols
                let manager:DefaultHealthSessionStateManager = DefaultHealthSessionStateManager.sharedstateManager
                manager.protocols = (NSUserDefaults.standardUserDefaults().objectForKey(defaulthealthSession.defaultSessionId) as? [[String:AnyObject]])!
                manager.identifier = defaulthealthSession.defaultSessionId
                
                //First check for duplicate records
                if alldefaultProtocols.count > 0 {
                    /* Logic for checking the protocols are the same*/
                    let defaultProtcolsArray = alldefaultProtocols.first!
                    var identifiersArray = [String]()
                    identifiersArray = defaultProtcolsArray.map{$0.identifier as! String!}
                    
                    if alldefaultProtocols.first!.count != Downloadedprotcols.count {
                        changedProtocols = "true"
                    }
                    else{
                        for object in Downloadedprotcols{
                            let Convertedobject = object
                            if identifiersArray.contains(Convertedobject){
                                continue
                            }else{
                                changedProtocols = "true"
                            }
                        }
                    }
                 /*
                        Change the order of protocols
                 */
                    if identifiersArray == Downloadedprotcols {
                    }else{
                        changedProtocols = "true"
                    }
                    
                }
                
                if duplicate.count > 0 && Namechanged.count > 0 && changedProtocols != "true"{
                     print("Default session Duplicates")
                }
                else
                {
                //Remove the existing objects in default session and its protocol
                 for session in allDefaultS {
                     let session = session
                     context.deleteObject(session)
                 }
                
                 for protocols in allDefaultSessionProtocols {
                     let DSprotocol = protocols
                     context.deleteObject(DSprotocol as NSManagedObject)
                  }

                 /*
                 Update the persistent event
                 */
                let persistentDefaultSession = CIDefaultSession.MR_findFirstOrCreateByAttribute("identifier", withValue: defaulthealthSession.defaultSessionId, inContext: context)
                
                defaulthealthSession.setupPersistentCalendarEvent(persistentDefaultSession)
                
                print(persistentDefaultSession)
                /*
                Insert and delete Protocols according the new protocols identifiers chain. The order is important
                */
               var persistentProtocols = persistentDefaultSession.protocols?.array as? [CIDefaultSessionProtocol] ?? []
                
                let protocolIdentifiers = defaultsession.protocols
                
                /*
                 - delete protocols that are not present anymore
                 */
                persistentProtocols = persistentProtocols.filter {
                    
                    let persistentProtocol = $0
                    
                    var valid = false
                    if let identifier = persistentProtocol.sessionIdentifier {
                        valid = protocolIdentifiers.contains(identifier)
                    }
                    
                    if !valid {
                        persistentProtocol.MR_deleteEntityInContext(context)
                    }
                    
                    return valid
                }
                
                /*
                 - create any new protocols
                 */
                let persistentProtocolIdentifiers = persistentProtocols.map {
                    $0.sessionIdentifier!
                }
                
                protocolIdentifiers.forEach {
                    
                    let identifier = $0
                    
                    if !persistentProtocolIdentifiers.contains(identifier) {
                        
                        let persistentProtocol = CIDefaultSessionProtocol.MR_createEntityInContext(context)
                        persistentProtocol!.sessionIdentifier = identifier
                        persistentProtocol!.identifier = identifier
                        
                        persistentProtocols.append(persistentProtocol!)
                    }
                }
                
                /*
                 - now persistent protocols are up-to-date, sort them
                 */
                persistentProtocols = persistentProtocols.sort {
                    
                    let protocol0 = $0
                    let protocol1 = $1
                    
                    let index0 = protocolIdentifiers.indexOf(protocol0.sessionIdentifier!)!
                    let index1 = protocolIdentifiers.indexOf(protocol1.sessionIdentifier!)!
                    
                    return index0 < index1
                }
                
                /*
                 - setup the new persistent protocols
                 */
                persistentDefaultSession.protocols = NSMutableOrderedSet.init(array: persistentProtocols)
                    
                }
            }
            // End of for loop
            /*
             Analyse the changes
             */
            // Delete the default session if it doesnt exist
            if(DefaultSessionWithProtocols.count == 0)
            {
                let allDefaultSessions = CIDefaultSession.MR_findAllInContext(context) as! [CIDefaultSession]
                let allDefaultSessionProtocols = CIDefaultSessionProtocol.MR_findAllInContext(context) as! [CIDefaultSessionProtocol]
                //Remove the existing objects in default session and its protocol
                for session in allDefaultSessions {
                    let session = session
                    context.deleteObject(session)
                }
                
                for protocols in allDefaultSessionProtocols {
                    let DSprotocol = protocols
                    context.deleteObject(DSprotocol as NSManagedObject)
                }
                
                DefaultHealthSessionStateManager.sharedstateManager.clearstate()
                
            }
            
            changed = self.hasChangesInContext(context)
            
            /*
             Save the context
             */
            context.MR_saveToPersistentStoreAndWait()
            
             /*
             Finalize
             */
            NSOperationQueue.mainQueue().addOperationWithBlock {
                completion(changed: changed)
            }
            
        }
        
        // add the operation
        let operation = CIPersistenceOperation(update)
        operation.name = "persistDefaultSession"
        operationQueue.addOperation(operation)
    }

    func fetchCalendarEventIdentifiersWithOperationQueue(operationQueue: NSOperationQueue, completion: (calendarEventIdentifiers: [String])->Void) {
		
		/*
		Initialize the fetch closure
		*/
		let fetch = {
			
			(context: NSManagedObjectContext) in
			
			let request = NSFetchRequest(entityName: "CICalendarEvent")
			var calendarEvents: [CICalendarEvent] = []
			
			do {
				
				calendarEvents = try context.executeFetchRequest(request) as! [CICalendarEvent]
			}
			catch {
				
				print("An error occured during fetching calendar events with their corresponding sessions: \(error)")
				abort()
			}
			
			/*
			Go through all the extracted calendar events and create the model objects
			*/
			var result: [String] = []

			for calendarEvent in calendarEvents {
				
				guard let identifier = calendarEvent.identifier else {
					continue
				}
				
				result.append(identifier)
			}
			
			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion(calendarEventIdentifiers: result)
			}
		}
		
		/*
		Perform the operation
		*/
		let operation = CIPersistenceOperation(fetch)
		operation.name = "fetchCalendarEvents"
		operationQueue.addOperation(operation)
	}
	
	func deleteCalendarEventsWithIdentifiers(calendarEventIdentifiers: [String], operationQueue: NSOperationQueue, completion: (deleted: Bool)->Void) {
		
		let delete = {
			
			(context: NSManagedObjectContext) in
			
			/*
			Delete the specified calendar events
			*/
			let predicate = NSPredicate(format: "identifier IN %@", calendarEventIdentifiers)
			CICalendarEvent.MR_deleteAllMatchingPredicate(predicate, inContext: context)

			let deleted = self.hasChangesInContext(context)
			
			/*
			Save the context
			*/
			context.MR_saveToPersistentStoreAndWait()
			
			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {completion(deleted: deleted)}
		}
		
		let operation = CIPersistenceOperation(delete)
		operation.name = "deleteCalendarEvents"
		operationQueue.addOperation(operation)
	}

	
	func fetchETagsForProtocols(identifiers: [String], withOperationQueue operationQueue: NSOperationQueue, completion: ([(identifier: String, eTag: String?)])->Void) {
		
		let fetch = {
			
			(context: NSManagedObjectContext) in
			
			var result: [(identifier: String, eTag: String?)] = []
			
			/*
			Actual fetch is performed synchronous on the context's own queue
			*/
			let request = NSFetchRequest(entityName: "CICalendarEventProtocol")
			request.resultType = .DictionaryResultType
			request.propertiesToFetch = ["identifier", "eTag"]
			request.predicate = NSPredicate(format: "identifier IN %@", identifiers)
			
			var fetchedData: [AnyObject] = []
			do {
				fetchedData = try context.executeFetchRequest(request)
			}
			catch {
				print("an error occured during fetching protocols' etags")
			}
			
			if let fetchedProtocolsData = fetchedData as? [[String: AnyObject]] {
				
				result = fetchedProtocolsData.flatMap({ (fetchedProtocolData: [String: AnyObject]) -> [(identifier: String, eTag: String?)] in

					let converted = [(identifier: fetchedProtocolData["identifier"] as! String, eTag: fetchedProtocolData["eTag"] as? String)]
					return converted
				})
			}

			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion(result)
			}
		}
		
		let operation = CIPersistenceOperation(fetch)
		operation.name = "fetchETags"
		operationQueue.addOperation(operation)
	}
    
    func fetchETagsForDefaultSessionProtocols(identifiers: [String], withOperationQueue operationQueue: NSOperationQueue, completion:([(identifier: String, eTag: String?)])->(Void)) {
        
        let fetch = {
        
        (context: NSManagedObjectContext) in
        
        var result: [(identifier: String, eTag: String?)] = []
        
        /*
         Actual fetch is performed synchronous on the context's own queue
         */
        let request = NSFetchRequest(entityName: "CIDefaultSessionProtocol")
        request.resultType = .DictionaryResultType
        request.propertiesToFetch = ["identifier","eTag"]
        request.returnsDistinctResults = true
        request.predicate = NSPredicate(format: "identifier IN %@", identifiers)
        
        var fetchedData: [AnyObject] = []
        do {
        fetchedData = try context.executeFetchRequest(request)
        }
        catch {
        print("an error occured during fetching protocols' etags")
        }
        
        if let fetchedProtocolsData = fetchedData as? [[String: AnyObject]] {
        
        result = fetchedProtocolsData.flatMap({ (fetchedProtocolData: [String: AnyObject]) -> [(identifier: String, eTag: String?)] in
        
        let converted = [(identifier: fetchedProtocolData["identifier"] as! String, eTag: fetchedProtocolData["eTag"] as? String)]
            return converted
        })
        }

        /*
         Finalize
        */
        NSOperationQueue.mainQueue().addOperationWithBlock {
        completion(result)
        }
        }
        
        let operation = CIPersistenceOperation(fetch)
        operation.name = "fetchETags"
        operationQueue.addOperation(operation)
    }

	
	func updateProtocols(protocols: [Protocol], withOperationQueue operationQueue: NSOperationQueue, completion: (changed: Bool)->Void) {
		
		let update = {
		
			(context: NSManagedObjectContext) in
			
			var changed = false

			for protocolItem in protocols {
				
				let persistentProtocol = CICalendarEventProtocol.MR_findFirstOrCreateByAttribute("identifier", withValue: protocolItem.identifier, inContext: context)
                
                let savedProtocol = CIProtocol.MR_findFirstOrCreateByAttribute("identifier", withValue: protocolItem.identifier, inContext: context)
                
                protocolItem.setupPersistentProtocol(savedProtocol, inContext: context)
				protocolItem.setupPersistentProtocol(persistentProtocol, inContext: context)
			}
			
			changed = self.hasChangesInContext(context)
			
			/*
			Save the context
			*/
			context.MR_saveToPersistentStoreAndWait()
			
			/*
			Finalize
			*/
			NSOperationQueue.mainQueue().addOperationWithBlock {
				completion(changed: changed)
			}
		}
		
		let operation = CIPersistenceOperation(update)
		operation.name = "updateProtocols"
		operationQueue.addOperation(operation)
	}

    func updateDefaultSessionProtocols(protocols: [Protocol], withOperationQueue operationQueue: NSOperationQueue, completion: (changed: Bool)->Void) {
        
        let update = {
            
            (context: NSManagedObjectContext) in
            
            var changed = false
            
            for protocolItem in protocols {
//                let deleteProtocols = CIDefaultSessionProtocol.MR_findByAttribute("identifier", withValue: protocolItem.identifier, inContext: context)
//                for deleteProtocol in deleteProtocols{
//                    context.deleteObject(deleteProtocol as! NSManagedObject)
//                }
//                
                let persistentProtocol = CIDefaultSessionProtocol.MR_findFirstOrCreateByAttribute("identifier", withValue: protocolItem.identifier, inContext: context)
                protocolItem.setupPersistentProtocol(persistentProtocol, inContext: context)
            }
            
            changed = self.hasChangesInContext(context)
            
            /*
             Save the context
             */
            
            context.MR_saveToPersistentStoreAndWait()
            
            /*
             Finalize
             */
            NSOperationQueue.mainQueue().addOperationWithBlock {
                completion(changed: changed)
            }
        }
        
        let operation = CIPersistenceOperation(update)
        operation.name = "updateProtocols"
        operationQueue.addOperation(operation)
    }

    
	private func hasChangesInContext(context: NSManagedObjectContext) -> Bool {
		
		let changed = context.insertedObjects.count > 0 || context.deletedObjects.count > 0 ||
			(context.updatedObjects.filter{$0.hasPersistentChangedValues == true}.count > 0)
		
		return changed
	}
    
}
