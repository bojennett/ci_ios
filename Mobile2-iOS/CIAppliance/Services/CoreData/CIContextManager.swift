//
//  CIContextManager.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 12/31/15.
//  Copyright © 2015 Productive Edge, LLC. All rights reserved.
//

import Foundation
import CoreData

class CIContextManager : NSObject {
	
	let storeName = "NewDataModel"
	let storeFilename = "NewDataModel.sqlite"
	
	lazy var applicationDocumentsDirectory: NSURL = {
		let urls = NSFileManager.defaultManager().URLsForDirectory(.DocumentDirectory, inDomains: .UserDomainMask)
		return urls[urls.count-1]
	}()
	
	lazy var managedObjectModel: NSManagedObjectModel = {
		let modelURL = NSBundle.mainBundle().URLForResource(self.storeName, withExtension:"momd")!
		return NSManagedObjectModel(contentsOfURL: modelURL)!
	}()
	
	lazy var persistentStoreCoordinator: NSPersistentStoreCoordinator = {

		let coordinator = NSPersistentStoreCoordinator(managedObjectModel: self.managedObjectModel)
		let url = self.applicationDocumentsDirectory.URLByAppendingPathComponent(self.storeFilename)
		
		var failureReason = "There was an error creating or loading the application's saved data."
		do {
			
			try coordinator.addPersistentStoreWithType(NSSQLiteStoreType, configuration: nil, URL: url, options: nil)
		}
		catch let error as NSError {
			
			print("CIContextManager persistentStoreCoordinator: \(error)")
			
			// Report any error we got.
			var dict = [String: AnyObject]()
			dict[NSLocalizedDescriptionKey] = "Failed to initialize the application's saved data"
			dict[NSLocalizedFailureReasonErrorKey] = failureReason
			
			dict[NSUnderlyingErrorKey] = error as NSError
			let wrappedError = NSError(domain: "YOUR_ERROR_DOMAIN", code: 9999, userInfo: dict)
			NSLog("Unresolved error \(wrappedError), \(wrappedError.userInfo)")

			abort()
		}
		
		return coordinator
	}()
	
	/**
		Gets a managed object context on the appropriate thread based on what thread you call it on.
	
		- Returns: NSManagedObjectContext
	*/
	func getContext() -> NSManagedObjectContext {
		if NSThread.isMainThread() {
			return foregroundManagedObjectContext
		} else {
			return backgroundManagedObjectContext
		}
	}
	
	lazy var foregroundManagedObjectContext: NSManagedObjectContext = {
        
        return NSManagedObjectContext.MR_defaultContext()
//		let coordinator = self.persistentStoreCoordinator
//		var managedObjectContext = NSManagedObjectContext(concurrencyType: .MainQueueConcurrencyType)
//		managedObjectContext.persistentStoreCoordinator = coordinator
//		
//		return managedObjectContext
	}()
	
	lazy var backgroundManagedObjectContext: NSManagedObjectContext = {
        
        return NSManagedObjectContext.MR_context()
//		let coordinator = self.persistentStoreCoordinator
//		var managedObjectContext = NSManagedObjectContext(concurrencyType: .PrivateQueueConcurrencyType)
//		managedObjectContext.persistentStoreCoordinator = coordinator
//		
//		return managedObjectContext
	}()

	/**
		Saves outstanding changes to the context
	*/
	func saveContext (context: NSManagedObjectContext) {
		if context.hasChanges {
			context.MR_saveToPersistentStoreAndWait()
		} else {
			print ("JRTEST Not saving, nothing to save")
		}
	}
	
	/**
		Deletes a managed object
	*/
	func deleteObject (oldObject : NSManagedObject) {
		let context = getContext()
		context.deleteObject(oldObject)
		saveContext(context)
	}

	func cleanup(completion: (success: Bool, error: NSError?) -> Void) {
		
		/*
		Cleanup the entire storage
		*/
		let coordinator = NSPersistentStoreCoordinator.MR_defaultStoreCoordinator()
		
		let context = NSManagedObjectContext(concurrencyType: .PrivateQueueConcurrencyType)
		context.persistentStoreCoordinator = coordinator
		
		let model = coordinator!.managedObjectModel

		var lastError: NSError?
		
		context.performBlockAndWait {
			
			() -> Void in
			
			for entityDescription in model {
				
				/*
				Fetch all items for the entity and request to delete them
				*/
				let name = (entityDescription as! NSEntityDescription).name!
				
				let fetchRequest = NSFetchRequest(entityName: name)
                
                do {
                    // Fetch all the records for deleting
                    let records =  try context.executeFetchRequest(fetchRequest) as! [NSManagedObject]
                    
                    // Delete all the records for cleanup process
                    for record in records
                    {
                        context.deleteObject(record)
                        
                    }

				}
				catch let error as NSError {
					
					print (error)
					lastError = error
				}
			}
			
			do {
				try context.save()
			}
			catch let error as NSError {
				
				print("CIContextManager cleanup: \(error)")
				lastError = error
			}
		}
		
		completion(success: true, error: lastError)
	}
	
	static let sharedManager: CIContextManager = {
		
		let manager = CIContextManager()
		return manager
	}()
}

extension NSManagedObjectModel: SequenceType {

	public func generate() -> NSFastGenerator {
	
		return NSFastGenerator(self)
	}
}
