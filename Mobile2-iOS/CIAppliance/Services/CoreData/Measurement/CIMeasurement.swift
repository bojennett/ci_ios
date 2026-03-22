//
//  CIMeasurement.swift
//  
//
//  Created by Vikrant Raghu on 11/23/16.
//
//

import Foundation
import CoreData

@objc(CIMeasurement)
class CIMeasurement: NSManagedObject {

// Insert code here to add functionality to your managed object subclass
    
    @NSManaged func addValuesObject(value: CIMeasurementValue)
    @NSManaged func removeValuesObject(value: CIMeasurementValue)
    @NSManaged func addValues(values: Set<CIMeasurementValue>)
    @NSManaged func removeValues(values: Set<CIMeasurementValue>)
    
    override func awakeFromInsert() {
        
        super.awakeFromInsert()
        
        setPrimitiveValue("", forKey: "uid")
        setPrimitiveValue(NSSet(), forKey: "values")
    }


}
