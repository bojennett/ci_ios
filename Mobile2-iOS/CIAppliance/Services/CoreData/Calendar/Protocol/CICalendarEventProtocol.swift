//
//  CICalendarEventProtocol.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/26/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation
import CoreData


class CICalendarEventProtocol: CIProtocol {

// Insert code here to add functionality to your managed object subclass
    convenience init(withprotocol protocols:CachedProtocol,insertIntoManagedObjectContext context: NSManagedObjectContext?)
    {
        let entity = NSEntityDescription.entityForName("CICalendarEventProtocol", inManagedObjectContext: context!)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)

        identifier = protocols.identifier
        eTag = protocols.eTag
        protocolElements = protocols.elementsData
        firstProtocolElementId = protocols.firstElementIdentifier
    }
    
}
