//
//  CICaringNote+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CICaringNote {

    @NSManaged var text: String?
    @NSManaged var queue: CICaringNotesQueue?

}
