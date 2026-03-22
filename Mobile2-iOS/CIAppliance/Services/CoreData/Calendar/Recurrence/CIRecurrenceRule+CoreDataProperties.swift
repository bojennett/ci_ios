//
//  CIRecurrenceRule+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/20/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIRecurrenceRule {

    @NSManaged var endDate: NSDate?
    @NSManaged var frequency: NSNumber?
    @NSManaged var interval: NSNumber?
    @NSManaged var monthdays: NSNumber?
    @NSManaged var startDate: NSDate?
    @NSManaged var weekdays: NSNumber?
    @NSManaged var calendarEvent: NSManagedObject?

}
