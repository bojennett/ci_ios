//
//  CIReminder+CoreDataProperties.swift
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

extension CIReminder {

    @NSManaged var dayMask: String?
    @NSManaged var endDate: NSDate?
    @NSManaged var expirationInHours: NSNumber?
    @NSManaged var isDefault: NSNumber?
    @NSManaged var isSubmitted: NSNumber?
    @NSManaged var recurrenceId: NSNumber?
    @NSManaged var startDate: NSDate?
    @NSManaged var text: String?
    @NSManaged var uid: String?

}
