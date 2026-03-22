//
//  CIAnswerSet.swift
//  
//
//  Created by Vikrant Raghu on 4/17/17.
//
//

import Foundation
import CoreData


class CIAnswerSet: NSManagedObject {

// Insert code here to add functionality to your managed object subclass
    @NSManaged var customerId: NSNumber!
    @NSManaged var highValue: NSNumber?
    @NSManaged var identifier: String!
    @NSManaged var isMultipleChoice: NSNumber!
    @NSManaged var lowValue: NSNumber?
    @NSManaged var name: String!
    @NSManaged var type: String?
    @NSManaged var minValue: NSNumber!
    @NSManaged var maxValue: NSNumber!
    @NSManaged var decimalPlaces: NSNumber?
    @NSManaged var element: CIElement?
    @NSManaged var highLabel: CIDisplayBlock?
    @NSManaged var lowLabel: CIDisplayBlock?
    @NSManaged var midLabel: CIDisplayBlock?
    @NSManaged var selectionAnswerChoices: NSOrderedSet!
    @NSManaged var labelAfterValue: CIDisplayBlock?
    
    // Back references
    @NSManaged var cIElement : CIElement!
    
    /**
     * Instantiate the instance using the passed dictionary values to set the properties values
     */
    convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIAnswerSet", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        if let customerIdValue = dictionary["CustomerId"] as? Int{
            customerId = customerIdValue
        }
        if let idValue = dictionary["Id"] as? String{
            identifier = idValue
        }
        if let isMultipleChoiceValue = dictionary["IsMultipleChoice"] as? Bool{
            isMultipleChoice = isMultipleChoiceValue
        }
        if let lowData = dictionary["LowLabel"] as? NSDictionary{
            lowLabel = CIDisplayBlock(fromDictionary: lowData, context:context)
        }
        if let midData = dictionary["MidLabel"] as? NSDictionary{
            midLabel = CIDisplayBlock(fromDictionary: midData, context:context)
        }
        if let highData = dictionary["HighLabel"] as? NSDictionary{
            highLabel = CIDisplayBlock(fromDictionary: highData, context:context)
        }
        if let highValueValue = dictionary["HighValue"] as? Int{
            highValue = highValueValue
        }
        if let lowValueValue = dictionary["LowValue"] as? Int{
            lowValue = lowValueValue
        }
        if let nameValue = dictionary["Name"] as? String{
            name = nameValue
        }
        if let minimumValue = dictionary["MinValue"] as? Int{
            minValue = minimumValue
        }
        if let maximumValue = dictionary["MaxValue"] as? Int{
            maxValue = maximumValue
        }
        if let numberofDecimalPlaces = dictionary["DecimalPlaces"] as? Int{
            decimalPlaces = numberofDecimalPlaces
        }
        if let labelData = dictionary["LabelAfterValue"] as? NSDictionary{
            labelAfterValue = CIDisplayBlock(fromDictionary: labelData, context:context)
        }
        if let selectionAnswerChoicesArray = dictionary["SelectionAnswerChoices"] as? [NSDictionary]{
            let selectionAnswerChoicesSet = NSMutableOrderedSet()
            for dic in selectionAnswerChoicesArray{
                let value = CISelectionAnswerChoice(fromDictionary: dic, context:context)
                selectionAnswerChoicesSet.addObject(value)
            }
            selectionAnswerChoices = selectionAnswerChoicesSet
        }
        if let typeValue = dictionary["Type"] as? String{
            type = typeValue
        }
    }
    
    /**
     * Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
     */
    func toDictionary() -> NSDictionary
    {
        let dictionary = NSMutableDictionary()
        
        dictionary["CustomerId"] = customerId
        if identifier != nil{
            dictionary["Id"] = identifier
        }
        dictionary["IsMultipleChoice"] = isMultipleChoice
        if name != nil{
            dictionary["Name"] = name
        }
        if lowLabel != nil{
            dictionary["LowLabel"] = lowLabel!.toDictionary()
        }
        if midLabel != nil{
            dictionary["MidLabel"] = midLabel!.toDictionary()
        }
        if highLabel != nil{
            dictionary["HighLabel"] = highLabel!.toDictionary()
        }
        if labelAfterValue != nil{
            dictionary["LabelAfterValue"] = labelAfterValue!.toDictionary()
        }
        if lowValue != nil{
            dictionary["LowValue"] = lowValue
        }
        if highValue != nil{
            dictionary["HighValue"] = highValue
        }
        if decimalPlaces  != nil {
            dictionary["DecimalPlaces"] = decimalPlaces
        }
        if selectionAnswerChoices != nil{
            var dictionaryElements = [NSDictionary]()
            for selectionAnswerChoicesElement in selectionAnswerChoices {
                dictionaryElements.append(selectionAnswerChoicesElement.toDictionary())
            }
            dictionary["SelectionAnswerChoices"] = dictionaryElements
        }
        if type != nil{
            dictionary["Type"] = type
        }
        if maxValue != nil{
            dictionary["MaxValue"] = maxValue
        }

        if minValue != nil{
            dictionary["MinValue"] = minValue
        }

        return dictionary
    }


}
