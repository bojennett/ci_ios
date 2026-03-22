//
//  CIAlert.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 12/29/15.
//	Copyright © 2015 Productive Edge. All rights reserved.
//

import Foundation
import CoreData

@objc
class CIAlert : NSManagedObject{

	@NSManaged var conditions : NSMutableSet!
	@NSManaged var alertSeverityId : String!
    @NSManaged var severityValue : NSNumber!

	// Back references
	@NSManaged var cIProtocolElement : CIProtocolElement!
	@NSManaged var cIHealthSessionElement : CIHealthSessionElement!
    @NSManaged var ciThresholds : Set<CIThreshold>!
    @NSManaged var ciDefaultSessionElement: CIDefaultSessionElement?

	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
        print("*^*^*^* CIAlert")
     //   print(dictionary)
        
		let entity = NSEntityDescription.entityForName("CIAlert", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)
		if let conditionsArray = dictionary["Conditions"] as? [NSDictionary]{
			let conditionsSet = NSMutableSet()
			for dic in conditionsArray{
				let value = CICondition(fromDictionary: dic, context:context)
				conditionsSet.addObject(value)
			}
			conditions = conditionsSet
		}
		if let alertSeverityIdValue = dictionary["AlertSeverityId"] as? String{
			alertSeverityId = alertSeverityIdValue
		} else if let alertSeverityIdValue = dictionary["Id"] as? String{
			alertSeverityId = alertSeverityIdValue
		}
        if let value = dictionary["Severity"] as? NSNumber{
            severityValue = value
        }
	}
    
    
    convenience init(fromSeverityId Severity: NSString, context: NSManagedObjectContext)	{
        print("*^*^*^* CIAlert")
        //   print(dictionary)
        
        let entity = NSEntityDescription.entityForName("CIAlert", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        if let alertSeverityIdValue = Severity as? String{
            alertSeverityId = alertSeverityIdValue
        }
    }
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> NSDictionary
	{
		let dictionary = NSMutableDictionary()
		if conditions != nil{
			var dictionaryElements = [NSDictionary]()
			for conditionsElement in conditions {
				dictionaryElements.append(conditionsElement.toDictionary())
			}
			dictionary["Conditions"] = dictionaryElements
		}
		if alertSeverityId != nil{
			dictionary["AlertSeverityId"] = alertSeverityId
		}
        
        if severityValue != nil{
            dictionary["Severity"] = severityValue
        }
		return dictionary
	}

}
