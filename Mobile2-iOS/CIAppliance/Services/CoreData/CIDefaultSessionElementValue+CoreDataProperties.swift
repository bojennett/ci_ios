//
//  CIDefaultSessionElementValue+CoreDataProperties.swift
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

extension CIDefaultSessionElementValue {

    @NSManaged var externalId: String?
    @NSManaged var externalScore: String?
    @NSManaged var internalId: String?
    @NSManaged var internalScore: String?
    @NSManaged var text: String?
    @NSManaged var type: String?
    @NSManaged var value: String?
    @NSManaged var ciDefaultElement: CIDefaultSessionElement?
    @NSManaged var measurement: CIMeasurement?
    @NSManaged var alertValue: CIAlert?

}
