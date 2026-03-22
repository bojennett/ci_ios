//
//  CIDefaultSessionElement.swift
//
//
//  Created by Vikrant Raghu on 5/2/17.
//
//

import Foundation
import CoreData


class CIDefaultSessionElement: NSManagedObject {
    
    // Insert code here to add functionality to your managed object subclass
    
    // Insert code here to add functionality to your managed object subclass
    /**
     * Instantiate the instance using the passed question to set the properties values
     */
    convenience init(fromQuestion anQuestion: CIProtocolElement, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDefaultSessionElement", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        defaultQuestion = anQuestion
        
        elementId = anQuestion.element!.identifier
        protocolElementId = anQuestion.identifier
        externalId = anQuestion.element!.externalId
        internalId = anQuestion.element!.internalId
        
        if anQuestion.element!.questionElementString != nil {
            text = anQuestion.element!.questionElementString.text
        }
        else if let elementText = anQuestion.element!.text {
            text = elementText.text
        }
        
        type = anQuestion.element!.type
        values = NSMutableOrderedSet()
        // multiChoiceAlerts = NSSet()
    }
    
    /**
     * Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
     */
    /**
     * Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
     */
    func toDictionary() -> NSDictionary
    {
        var isMultiSelect = false
        
        let dictionary = NSMutableDictionary()
        
        if answeredDate != nil{
            dictionary["AnsweredUtc"] = answeredDate?.toUtcString()
        }
        
        dictionary["AnsweredTz"] = NSTimeZone.localTimeZone().name
        
        if elementId != nil{
            dictionary["ElementId"] = elementId
        }
        
        if externalId != nil{
            dictionary["ExternalId"] = externalId
        }
        
        if internalId != nil{
            dictionary["InternalId"] = internalId
        }
        
        if let text = text {
            dictionary["Text"] = text
        }
        
        if let media = defaultQuestion?.element!.media {
            
            dictionary["MediaType"] = media.type
            dictionary["MediaId"] = media.identifier
            dictionary["MediaName"] = media.name
        }
        
        if type != nil{
            dictionary["Type"] = type
        }
        
        if mediaId != nil{
            dictionary["MediaId"] = mediaId
        }
        
        if mediaTyoe != nil{
            dictionary["MediaType"] = mediaTyoe
        }
        
        if mediaName != nil{
            dictionary["MediaName"] = mediaName
        }
        
        if values != nil{
            var dictionaryElements = [NSDictionary]()
            for valuesElement in values! {
                let elementValue = valuesElement as! CIDefaultSessionElementValue
                dictionaryElements.append(elementValue.toDictionary())
            }
            dictionary["Values"] = dictionaryElements
        }
        
        if alert != nil {
            dictionary["Alert"] = true
            if alert!.alertSeverityId != nil {
                dictionary["AlertSeverityId"] = alert!.alertSeverityId
            }
        }
        return dictionary
    }
    
}
