//
//  CIMeasurementValue+CoreDataProperties.swift
//  
//
//  Created by Vikrant Raghu on 12/20/16.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIMeasurementValue {

    @NSManaged var name: String?
    @NSManaged var typeId: NSNumber?
    @NSManaged var uid: String?
    @NSManaged var unit: String?
    @NSManaged var value: NSNumber?
    @NSManaged var measurement: CIMeasurement?

}
