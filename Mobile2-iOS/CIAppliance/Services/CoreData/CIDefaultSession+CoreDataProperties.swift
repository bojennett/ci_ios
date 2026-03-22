//
//  CIDefaultSession+CoreDataProperties.swift
//  
//
// Created by Barath Vijayaraghavan on 1/25/17.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIDefaultSession {

    @NSManaged var identifier: String?
    @NSManaged var isExecuted: NSNumber?
    @NSManaged var name: String?
    @NSManaged var protocolOrder: NSNumber?
    @NSManaged var defaultSessionElements: NSMutableOrderedSet?
    @NSManaged var protocols: NSOrderedSet?
    @NSManaged var relatedProtocol: CIDefaultSessionProtocol?

}
