//
//  CIMeasurementValue.swift
//  
//
//  Created by Vikrant Raghu on 12/20/16.
//
//

import Foundation
import CoreData

@objc(CIMeasurementValue)
class CIMeasurementValue: NSManagedObject {
    
    override func awakeFromInsert() {
        
        super.awakeFromInsert()
        
        setPrimitiveValue("", forKey: "uid")
        setPrimitiveValue("", forKey: "unit")
    }
}
