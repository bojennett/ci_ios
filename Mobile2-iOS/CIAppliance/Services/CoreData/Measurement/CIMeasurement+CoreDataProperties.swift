//
//  CIMeasurement+CoreDataProperties.swift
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

extension CIMeasurement {

    @NSManaged var captureTimeZone: String?
    @NSManaged var dateCaptured: NSDate?
    @NSManaged var deviceInfo: NSData?
    @NSManaged var deviceRawData: NSData?
    @NSManaged var manualEntry: NSNumber?
    @NSManaged var pendingPost: NSNumber?
    @NSManaged var processingType: NSNumber?
    @NSManaged var type: NSNumber?
    @NSManaged var uid: String?
    @NSManaged var defaultSessionElementValue: CIDefaultSessionElementValue?
    @NSManaged var healthSessionElementValue: CIHealthSessionElementValue?
    @NSManaged var values: NSSet?

}
