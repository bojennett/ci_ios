//
//  DecommissionPersistenceManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class DecommissionPersistenceManager: NSObject {
	
	func cleanup(completion: (success: Bool, error: NSError?) -> Void) {
		
		CIContextManager.sharedManager.cleanup(completion)
	}
}
