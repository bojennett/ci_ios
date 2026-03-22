//
//  CICalendarEvent+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CICalendarEvent {

    @NSManaged var expirationMinutes: NSNumber?
    @NSManaged var identifier: String?
    @NSManaged var name: String?
    @NSManaged var scheduleDate: NSDate?
    @NSManaged var scheduleTimeZone: String?
    @NSManaged var occurrences: NSSet?
    @NSManaged var protocols: NSOrderedSet?
    @NSManaged var recurrenceRules: NSSet?

}
