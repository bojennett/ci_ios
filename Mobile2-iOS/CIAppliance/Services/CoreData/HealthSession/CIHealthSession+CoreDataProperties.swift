//
//  CIHealthSession+CoreDataProperties.swift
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

extension CIHealthSession {

    @NSManaged var completionDate: NSDate?
    @NSManaged var completionTimeZone: String?
    @NSManaged var identifier: String?
    @NSManaged var isPrivate: NSNumber?
    @NSManaged var startDate: NSDate?
    @NSManaged var startTimeZone: String?
    @NSManaged var submissionDate: NSDate?
    @NSManaged var calendarItem: CICalendarEventOccurrence?
    @NSManaged var relatedProtocol: CIHealthSessionProtocol?
//    @NSManaged var sessionElements: NSOrderedSet?

}
