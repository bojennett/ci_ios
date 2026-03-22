//
//	CICondition.swift
//
//	Create by Joshua Ryan on 29/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.

import Foundation
import CoreData

@objc
class CICondition : NSManagedObject{
	
	@NSManaged var operand : String!
	@NSManaged var conditionOperator : String!
	@NSManaged var value : String!
	
	// Back references
	@NSManaged var alert : CIAlert!
	@NSManaged var branch : CIBranch!
	
	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
		let entity = NSEntityDescription.entityForName("CICondition", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		if let operandValue = dictionary["Operand"] as? String{
			operand = operandValue
		}
		if let operatorValue = dictionary["Operator"] as? String{
			conditionOperator = operatorValue
		}
		if let valueValue = dictionary["Value"] as? String{
			value = valueValue
		}
	}
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> NSDictionary
	{
		let dictionary = NSMutableDictionary()

		if operand != nil{
			dictionary["Operand"] = operand
		}
		if conditionOperator != nil{
			dictionary["Operator"] = conditionOperator
		}
		if value != nil{
			dictionary["Value"] = value
		}
		return dictionary
	}

}