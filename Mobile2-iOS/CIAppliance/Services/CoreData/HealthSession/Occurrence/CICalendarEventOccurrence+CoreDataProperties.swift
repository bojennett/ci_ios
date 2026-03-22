//
//  CICalendarEventOccurrence+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/25/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CICalendarEventOccurrence {

    @NSManaged var expirationDate: NSDate?
    @NSManaged var identifier: String?
    @NSManaged var scheduleDate: NSDate?
    @NSManaged var status: NSNumber?
    @NSManaged var name: String?
    @NSManaged var scheduleTimeZone: String?
    @NSManaged var event: CICalendarEvent?
    @NSManaged var healthSessions: NSOrderedSet?

}
