//
//	CIDisplayBlock.swift
//
//	Create by Joshua Ryan on 29/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.

import Foundation
import CoreData

@objc
class CIDisplayBlock : NSManagedObject {
    
    //	// Back references
    //	@NSManaged var ciProtocol : CIProtocol
    //	@NSManaged var ciAnswerSetForHigh : CIAnswerSet
    //	@NSManaged var ciAnswerSetForMid : CIAnswerSet
    //	@NSManaged var ciAnswerSetForLow : CIAnswerSet
    //	@NSManaged var ciSelectionChoice : CISelectionAnswerChoice
    //	@NSManaged var ciElementForString : CIElement
    //	@NSManaged var ciElementForText : CIElement
    
    /**
     * Instantiate the instance using the passed dictionary values to set the properties values
     */
    convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIDisplayBlock", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        if let descriptionFieldValue = dictionary["Description"] as? String{
            details = descriptionFieldValue
        }
        if let languageValue = dictionary["Language"] as? String{
            language = languageValue
        }
        if let pronounciationValue = dictionary["Pronounciation"] as? String{
            pronounciation = pronounciationValue
        }
        if let valueValue = dictionary["Value"] as? String{
            text = valueValue
        }
    }
    
    /**
     * Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
     */
    func toDictionary() -> NSDictionary
    {
        let dictionary = NSMutableDictionary()
        
        if let details = details {
            dictionary["Description"] = details
        }
        if language != nil{
            dictionary["Language"] = language
        }
        if pronounciation != nil{
            dictionary["Pronounciation"] = pronounciation
        }
        if text != nil{
            dictionary["Value"] = text
        }
        return dictionary
    }
    
}