//
//  CIElement+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 2/9/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIElement {

    @NSManaged var customerId: NSNumber?
    @NSManaged var externalId: String?
    @NSManaged var identifier: String!
    @NSManaged var internalId: String?
    @NSManaged var measurementType: NSNumber?
    @NSManaged var name: String?
    @NSManaged var type: String?
    @NSManaged var assessmentType: String?
    @NSManaged var answerChoiceIds: NSSet!
    @NSManaged var answerSet: CIAnswerSet?
    @NSManaged var ciProtocolElement: CIProtocolElement?
    @NSManaged var ciQuestionResult: CIHealthSessionElement?
    @NSManaged var media: CIMedia!
    @NSManaged var questionElementString: CIDisplayBlock!
    @NSManaged var text: CIDisplayBlock!

}
