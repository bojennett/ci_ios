//
//	CISelectionAnswerChoice.swift
//
//	Create by Joshua Ryan on 29/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.


import Foundation
import CoreData

@objc
class CISelectionAnswerChoice : NSManagedObject{

	@NSManaged var answerString : CIDisplayBlock!
	@NSManaged var identifier : String!
	@NSManaged var isOpenEnded : NSNumber!
	
	// Back references
	@NSManaged var cIAnswerSet : CIAnswerSet!
	
	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
		let entity = NSEntityDescription.entityForName("CISelectionAnswerChoice", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		if let answerStringData = dictionary["AnswerString"] as? NSDictionary{
			answerString = CIDisplayBlock(fromDictionary: answerStringData, context:context)
		}
		if let idValue = dictionary["Id"] as? String{
			identifier = idValue
		}
		if let isOpenEndedValue = dictionary["IsOpenEnded"] as? Bool{
			isOpenEnded = isOpenEndedValue
		}
	}
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> NSDictionary
	{
		let dictionary = NSMutableDictionary()

		if answerString != nil{
			dictionary["AnswerString"] = answerString.toDictionary()
		}
		if identifier != nil{
			dictionary["Id"] = identifier
		}
		dictionary["IsOpenEnded"] = isOpenEnded
		return dictionary
	}
	
}