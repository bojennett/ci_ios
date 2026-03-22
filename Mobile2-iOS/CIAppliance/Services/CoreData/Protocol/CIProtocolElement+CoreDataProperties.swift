//
//  CIProtocolElement+CoreDataProperties.swift
//  
//
//  Created by Vikrant Raghu on 11/23/16.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIProtocolElement {

    @NSManaged var identifier: String?
    @NSManaged var nextProtocolElementId: String?
    @NSManaged var sort: NSNumber?
    @NSManaged var alerts: NSSet?
    @NSManaged var branches: NSSet?
    @NSManaged var ciProtocol: CIProtocol?
    @NSManaged var element: CIElement?
    @NSManaged var healthSessionElement: CIHealthSessionElement?
    @NSManaged var defaultSessionElement: CIDefaultSessionElement?

}
