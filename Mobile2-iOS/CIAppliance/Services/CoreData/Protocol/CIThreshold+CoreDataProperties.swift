//
//  CIThreshold+CoreDataProperties.swift
//  
//
//  Created by Barath Vijayaraghavan on 2/7/17.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIThreshold {
    
    @NSManaged var customerId: NSNumber!
    @NSManaged var identifier: String!
    @NSManaged var isDelete: NSNumber?
    @NSManaged var maxValue: NSNumber!
    @NSManaged var minValue: NSNumber!
    @NSManaged var name: String!
    @NSManaged var type: String!
    @NSManaged var unit: String!
    @NSManaged var alert: CIAlert!
    
}
