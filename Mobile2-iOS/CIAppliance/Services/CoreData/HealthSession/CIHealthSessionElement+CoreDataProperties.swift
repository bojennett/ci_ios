//
//  CIHealthSessionElement+CoreDataProperties.swift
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

extension CIHealthSessionElement {

    @NSManaged var answeredDate: NSDate?
    @NSManaged var answeredTimeZone: String?
    @NSManaged var elementId: String?
    @NSManaged var externalId: String?
    @NSManaged var identifier: String?
    @NSManaged var internalId: String?
    @NSManaged var mediaId: String?
    @NSManaged var mediaName: String?
    @NSManaged var mediaType: String?
    @NSManaged var protocolElementId: String?
    @NSManaged var text: String?
    @NSManaged var type: String?
    @NSManaged var alert: CIAlert?
    @NSManaged var assessmentMedia: CIAssessmentMedia?
    @NSManaged var ciSession: CIHealthSession?
    @NSManaged var question: CIProtocolElement?
    @NSManaged var values: NSOrderedSet?
    @NSManaged var multiChoiceAlerts: NSSet?

}
