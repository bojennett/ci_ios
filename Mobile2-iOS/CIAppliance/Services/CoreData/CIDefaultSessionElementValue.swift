//
//  CIDefaultSessionElementValue.swift
//
//
//  Created by Vikrant Raghu on 11/23/16.
//
//

import Foundation
import CoreData


class CIDefaultSessionElementValue: NSManagedObject {
    
    // Insert code here to add functionality to your managed object subclass
    
    /**
     * Instantiate the instance using the passed dictionary values to set the properties values
     */
    convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        if let externalIdValue = dictionary["ExternalId"] as? String{
            externalId = externalIdValue
        }
        if let externalScoreValue = dictionary["ExternalScore"] as? String{
            externalScore = externalScoreValue
        }
        if let internalIdValue = dictionary["InternalId"] as? String{
            internalId = internalIdValue
        }
        if let internalScoreValue = dictionary["InternalScore"] as? String{
            internalScore = internalScoreValue
        }
        if let textValue = dictionary["Text"] as? String{
            text = textValue
        }
        if let typeValue = dictionary["Type"] as? String{
            type = typeValue
        }
        if let valueValue = dictionary["Value"] as? String{
            value = valueValue
        }
    }
    
    /*
     * Instantiate the instance using the passed question to set the properties values
     */
    convenience init(fromAnswer answer: CISelectionAnswerChoice, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        type = "SelectionAnswer"
        value = answer.identifier
        text = answer.answerString.text
    }
    
    /**
     Instantiate the instance using the selected measurement to set the property value the measurement is optional, because there is possibility that patient has cancelled it
     */
    convenience init(forMeasurement measurement: CIMeasurement?, context: NSManagedObjectContext) {
        
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        type = "MeasurementAnswer"
        
        /*
         Link the measurement
         */
        self.measurement = measurement
    }
    
    /**
     * Instantiate the instance using the passed range value
     */
    convenience init(fromRangeValue answer: AnyObject, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        type = "ScaleAnswer"
        value = String(answer)
    }
    
    /**
     * Instantiate the instance using the passed range value
     */
    convenience init(fromRangeValuewithNumericInput answer: AnyObject, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        type = "NumericAnswers"
        value = String(answer)
    }
    
    
    
    /**
     * Instantiate the instance using the passed range value
     */
    convenience init(fromTextValue answer: String, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        type = "OpenEndedAnswer"
        value = answer
    }
    
    
    convenience init(fromMediaBucket mediaBucketID: String, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElementValue", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        type = "StethoscopeAnswer"
        value = mediaBucketID
    }
    
    func toDictionary() -> NSDictionary
    {
        var dictionary: [String : AnyObject]! = [:]
        
        if type != nil{
            dictionary["Type"] = type
        }
        
        if let measurement = measurement {
            
            if let modelMeasurement = VitalsPersistenceManager.measurementsFromMeasurementsDB([measurement]).first {
                dictionary["value"] = MeasurementNetworkManager.serializeMeasurement(modelMeasurement.0, withValues: modelMeasurement.1)
            }
        }
        else {
            
            if externalId != nil{
                dictionary["ExternalId"] = externalId
            }
            if externalScore != nil{
                dictionary["ExternalScore"] = externalScore
            }
            if internalId != nil{
                dictionary["InternalId"] = internalId
            }
            if internalScore != nil{
                dictionary["InternalScore"] = internalScore
            }
            if text != nil{
                dictionary["Text"] = text
            }
            if value != nil{
                if type == "Scale" {
                    dictionary["Value"] = Int(value!)
                } else {
                    dictionary["Value"] = value
                }
            }
            
            if alertValue != nil
            {
                dictionary["Alert"] = true
                dictionary["AlertSeverityId"] = alertValue?.alertSeverityId
            }
        }
        
        return dictionary
    }
    
    
    
}
