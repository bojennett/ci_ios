//
//	CIProtocolElement.swift
//
//	Create by Joshua Ryan on 29/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.

import Foundation
import CoreData

@objc
class CIProtocolElement : NSManagedObject{

//	@NSManaged var alerts : NSMutableSet!
//	@NSManaged var branches : NSMutableSet!
//	@NSManaged var element : CIElement!
//	@NSManaged var identifier : String!
//	@NSManaged var nextProtocolElementId : String!
//	@NSManaged var sort : NSNumber!
//
//	@NSManaged var healthSessionElement: CIHealthSessionElement?
//	
//	// Back references
//	@NSManaged var ciProtocol : CIProtocol!
	
	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: [String: AnyObject], context: NSManagedObjectContext)	{
		
		let entity = NSEntityDescription.entityForName("CIProtocolElement", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		if let alertsArray = dictionary["Alerts"] as? [NSDictionary]{
			let alertsSet = NSMutableSet()
			for dic in alertsArray{
				let value = CIAlert(fromDictionary: dic, context:context)
				alertsSet.addObject(value)
			}
			alerts = alertsSet
		}
		if let branchesArray = dictionary["Branches"] as? [[String: AnyObject]] {
			
			let branchesSet = NSMutableSet()
			for dic in branchesArray {
				let value = CIBranch(fromDictionary: dic, context:context)
				branchesSet.addObject(value)
			}
			branches = branchesSet
		}
		if let elementData = dictionary["Element"] as? NSDictionary{
			element = CIElement(fromDictionary: elementData, context:context)
		}
		if let idValue = dictionary["Id"] as? String{
			identifier = idValue
		}
		if let nextProtocolElementIdValue = dictionary["NextProtocolElementId"] as? String{
			nextProtocolElementId = nextProtocolElementIdValue
		}
		if let sortValue = dictionary["Sort"] as? Int{
			sort = sortValue
		}
	}
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> [String: AnyObject]
	{
		var dictionary: [String: AnyObject] = [:]

		if alerts != nil{
			var dictionaryElements = [NSDictionary]()
			for alertsElement in alerts! {
				dictionaryElements.append(alertsElement.toDictionary())
			}
			dictionary["Alerts"] = dictionaryElements
		}
		if branches != nil{
			var dictionaryElements = [NSDictionary]()
			for branchesElement in branches! {
				dictionaryElements.append(branchesElement.toDictionary())
			}
			dictionary["Branches"] = dictionaryElements
		}
		if element != nil{
			dictionary["Element"] = element!.toDictionary()
		}
		if identifier != nil{
			dictionary["Id"] = identifier
		}
		if nextProtocolElementId != nil{
			dictionary["NextProtocolElementId"] = nextProtocolElementId
		}
		dictionary["Sort"] = sort
		
		return dictionary
	}
	
}