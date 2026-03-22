//
//  CIAnswerChoiceId.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 12/30/15.
//	Copyright © 2015 Productive Edge. All rights reserved.
//

import Foundation
import CoreData

@objc
class CIAnswerChoiceId : NSManagedObject{
	
	@NSManaged var identifier : String!
	@NSManaged var value : String!
	@NSManaged var internalId : String!
	@NSManaged var externalId : String!
	@NSManaged var internalScore : String!
	@NSManaged var externalScore : String!

	// Back references
	@NSManaged var element : CIElement
	
	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
		let entity = NSEntityDescription.entityForName("CIAnswerChoiceId", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		if let idValue = dictionary["Id"] as? String{
			identifier = idValue
		}
		if let valueValue = dictionary["Value"] as? String{
			value = valueValue
		}
		if let internalIdValue = dictionary["InternalId"] as? String{
			internalId = internalIdValue
		}
		if let externalIdValue = dictionary["ExternalId"] as? String{
			externalId = externalIdValue
		}
		if let internalScoreValue = dictionary["InternalScore"] as? String{
			internalScore = internalScoreValue
		}
		if let externalScoreValue = dictionary["ExternalScore"] as? String{
			externalScore = externalScoreValue
		}
	}
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> NSDictionary
	{
		let dictionary = NSMutableDictionary()

		if identifier != nil{
			dictionary["Id"] = identifier
		}
		if value != nil{
			dictionary["Value"] = value
		}
		if internalId != nil{
			dictionary["InternalId"] = internalId
		}
		if externalId != nil{
			dictionary["ExternalId"] = externalId
		}
		if internalScore != nil{
			dictionary["InternalScore"] = internalScore
		}
		if externalScore != nil{
			dictionary["ExternalScore"] = externalScore
		}

		return dictionary
	}
	
}
