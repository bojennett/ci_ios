//
//	CIMedia.swift
//
//	Create by Joshua Ryan on 30/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.
import Foundation
import CoreData

@objc
class CIMedia : NSManagedObject{

	@NSManaged var type : String?
	@NSManaged var contentType : String!
	@NSManaged var descriptionField : String!
	@NSManaged var identifier : String!
	@NSManaged var mediaUrl : String?
	@NSManaged var name : String!
	@NSManaged var originalFileName : String!
	@NSManaged var thumbnailUrl : String!

	// Back references
	@NSManaged var ciElement : CIElement!

	/**
	 * Instantiate the instance using the passed dictionary values to set the properties values
	 */
	convenience init(withType typeValue: String?, fromDictionary dictionary: NSDictionary, inContext context: NSManagedObjectContext) {

		let entity = NSEntityDescription.entityForName("CIMedia", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		type = typeValue
		
		if let contentTypeValue = dictionary["ContentType"] as? String{
			contentType = contentTypeValue
		}
		if let descriptionFieldValue = dictionary["Description"] as? String{
			descriptionField = descriptionFieldValue
		}
		if let idValue = dictionary["Id"] as? String{
			identifier = idValue
		}
		if let mediaUrlValue = dictionary["MediaUrl"] as? String{
			mediaUrl = mediaUrlValue
		}
		if let nameValue = dictionary["Name"] as? String{
			name = nameValue
		}
		if let originalFileNameValue = dictionary["OriginalFileName"] as? String{
			originalFileName = originalFileNameValue
		}

		if let thumbnailUrlValue = dictionary["ThumbnailUrl"] as? String{
			thumbnailUrl = thumbnailUrlValue
		}
	}

	/**
	 * Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	 */
	func toDictionary() -> NSDictionary
	{
		let dictionary = NSMutableDictionary()

        if type != nil{
            dictionary["MediaType"] = type
        }
        if contentType != nil{
			dictionary["ContentType"] = contentType
		}
		if descriptionField != nil{
			dictionary["Description"] = descriptionField
		}
		if identifier != nil{
			dictionary["Id"] = identifier
		}
		if mediaUrl != nil{
			dictionary["MediaUrl"] = mediaUrl
		}
		if name != nil{
			dictionary["Name"] = name
		}
		if originalFileName != nil{
			dictionary["OriginalFileName"] = originalFileName
		}
		if thumbnailUrl != nil{
			dictionary["ThumbnailUrl"] = thumbnailUrl
		}
		return dictionary
	}

}