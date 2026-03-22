//
//  CIConnectionInfo+CoreDataProperties.swift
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

extension CIConnectionInfo {

    @NSManaged var cultureId: String
    @NSManaged var extractService: String?
    @NSManaged var importDataService: String?
    @NSManaged var protocolService: String?
    @NSManaged var securityService: String?
    @NSManaged var sharedSecret: String?
    @NSManaged var soapPassword: String?
    @NSManaged var soapUsername: String?
    @NSManaged var universalId: String?
    @NSManaged var userLookupService: String?
	
    @NSManaged var patient: CIPatient?

}
