//
//  CIAction+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/14/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIAction {

    @NSManaged var actionOrder: NSNumber?
    @NSManaged var componentID: String?
    @NSManaged var reminderId: String?

}
