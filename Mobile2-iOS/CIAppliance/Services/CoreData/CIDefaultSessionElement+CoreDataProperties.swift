//
//  CIDefaultSessionElement+CoreDataProperties.swift
//  
//
//  Created by Vikrant Raghu on 5/2/17.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIDefaultSessionElement {

    @NSManaged var answeredDate: NSDate?
    @NSManaged var answeredTimezone: String?
    @NSManaged var elementId: String?
    @NSManaged var externalId: String?
    @NSManaged var identifier: String?
    @NSManaged var internalId: String?
    @NSManaged var mediaId: String?
    @NSManaged var mediaName: String?
    @NSManaged var mediaTyoe: String?
    @NSManaged var protocolElementId: String?
    @NSManaged var text: String?
    @NSManaged var type: String?
    @NSManaged var alert: CIAlert?
    @NSManaged var assesmentMedia: CIAssessmentMedia?
    @NSManaged var ciDefaultSession: CIDefaultSession?
    @NSManaged var defaultQuestion: CIProtocolElement?
    @NSManaged var values: NSOrderedSet?
    @NSManaged var multiChoiceAlerts: NSSet?

}
