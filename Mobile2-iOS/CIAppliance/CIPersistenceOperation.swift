//
//  CIPersistenceOperation.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/1/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

/**
CIPersistenceOperation allows to serially execute a specified closure in scope of implicitly created private NSManagedObjectContext. This basically allowes CoreData-related background processing wrapped with NSOperation-related stuff, which is convenient for specifying depencencies, etc
*/

import UIKit

class CIPersistenceOperation: NSOperation {
	
	init(_ aClosure: (context: NSManagedObjectContext)->Void) {
		
		closure = aClosure
		super.init()
	}
	
	override func main() {
		
		guard !cancelled else {
			return
		}

//		let context = NSManagedObjectContext(concurrencyType: .PrivateQueueConcurrencyType)
//		context.parentContext = NSManagedObjectContext.MR_rootSavingContext()

		let context = NSManagedObjectContext.MR_context()

		context.performBlockAndWait {
			
			self.closure(context)
		}
	}
	
	private let closure: (NSManagedObjectContext)->Void
}
