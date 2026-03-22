//
//  CIProtocol+CoreDataProperties.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIProtocol {

    @NSManaged var eTag: String?
//    @NSManaged var firstProtocolElementId: String?
    @NSManaged var identifier: String?
//    @NSManaged var isPrivate: NSNumber?
//    @NSManaged var name: CIDisplayBlock?
//    @NSManaged var protocolElements: NSOrderedSet?

}
