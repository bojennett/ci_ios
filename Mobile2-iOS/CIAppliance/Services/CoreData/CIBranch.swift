//
//	CIBranche.swift
//
//	Create by Joshua Ryan on 27/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.

import Foundation
import CoreData

@objc
class CIBranch : NSManagedObject{

	@NSManaged var conditions : NSMutableSet!
	@NSManaged var nextProtocolElementId : String!
	@NSManaged var thresholdAlertSeverityId : String!

	// Back references
	@NSManaged var cIProtocolElement : CIProtocolElement!
	
	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: [String: AnyObject], context: NSManagedObjectContext)	{

		let entity = NSEntityDescription.entityForName("CIBranch", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

        print("*#*#*#* CIBranch")
        print(dictionary)
        
        if let conditionsArray = dictionary["Conditions"] as? [NSDictionary]{
			let conditionsSet = NSMutableSet()
			for dic in conditionsArray{
				let value = CICondition(fromDictionary: dic, context:context)
				conditionsSet.addObject(value)
			}
			conditions = conditionsSet
		}
		if let nextProtocolElementIdValue = dictionary["NextProtocolElementId"] as? String{
			nextProtocolElementId = nextProtocolElementIdValue
		}
		if let thresholdAlertSeverityValue = dictionary["ThresholdAlertSeverityId"] as? String{
			thresholdAlertSeverityId = thresholdAlertSeverityValue
		}
	}
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> [String: AnyObject]
	{
		var dictionary: [String: AnyObject] = [:]
		
		if conditions != nil{
			var dictionaryElements = [NSDictionary]()
			for conditionsElement in conditions {
				dictionaryElements.append(conditionsElement.toDictionary())
			}
			dictionary["Conditions"] = dictionaryElements
		}
		if nextProtocolElementId != nil{
			dictionary["NextProtocolElementId"] = nextProtocolElementId
		}
		if thresholdAlertSeverityId != nil{
			dictionary["ThresholdAlertSeverityId"] = thresholdAlertSeverityId
		}
		return dictionary
	}
	
}
