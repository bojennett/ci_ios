//
//  CIPatient+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIPatient {

    @NSManaged var firstName: String
    @NSManaged var hashedIdentifier: String?
    @NSManaged var identifier: String
    @NSManaged var gender: NSNumber
    @NSManaged var dateOfBirth: NSDate
    @NSManaged var status: NSNumber
    @NSManaged var connectionInfo: CIConnectionInfo?

}
