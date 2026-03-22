//
//  CIDefaultSessionProtocol+CoreDataProperties.swift
//  
//
//  Created by Vikrant Raghu on 12/15/16.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIDefaultSessionProtocol {

    @NSManaged var sessionIdentifier: String?
    @NSManaged var defaultsessionevent: CIDefaultSession?
    @NSManaged var defaultSession: CIDefaultSession?

}
