////
////  CIAudioFileMedia.swift
////  CIAppliance
////
////  Created by Joshua Ryan on 12/30/15.
////	Copyright © 2015 Productive Edge. All rights reserved.
////
//
//import Foundation
//import CoreData
//
//@objc
//class CIAudioFileMedia : NSManagedObject {
//
//	@NSManaged var guid : String!
//	//dynamic var content : String! TODO: base 64 encoded media content
//	@NSManaged var name : String!
//	@NSManaged var descriptionField : String!
//	@NSManaged var contentType : String!
//
//	// Back references
//	@NSManaged var label : CIDisplayBlock!
//
//	/**
//	* Instantiate the instance using the passed dictionary values to set the properties values
//	*/
//	convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
//		let entity = NSEntityDescription.entityForName("CIAudioFileMedia", inManagedObjectContext: context)!
//		self.init(entity: entity, insertIntoManagedObjectContext: context)
//
//		if let idValue = dictionary["Id"] as? String{
//			guid = idValue
//		}
//		if let nameValue = dictionary["Name"] as? String{
//			name = nameValue
//		}
//		if let descriptionFieldValue = dictionary["Description"] as? String{
//			descriptionField = descriptionFieldValue
//		}
//		if let contentTypeValue = dictionary["ContentType"] as? String{
//			contentType = contentTypeValue
//		}
//	}
//	
//	/**
//	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
//	*/
//	func toDictionary() -> NSDictionary
//	{
//		let dictionary = NSMutableDictionary()
//
//		if guid != nil{
//			dictionary["Id"] = guid
//		}
//		if name != nil{
//			dictionary["Name"] = name
//		}
//		if descriptionField != nil{
//			dictionary["Description"] = descriptionField
//		}
//		if contentType != nil{
//			dictionary["ContentType"] = contentType
//		}
//		return dictionary
//	}
//
//}
