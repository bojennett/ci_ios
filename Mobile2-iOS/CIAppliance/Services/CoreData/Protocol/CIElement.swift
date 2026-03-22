//
//	CIElement.swift
//
//	Create by Joshua Ryan on 29/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.

import Foundation
import CoreData

@objc
class CIElement : NSManagedObject{
	
	/**
	* Instantiate the instance using the passed dictionary values to set the properties values
	*/
	convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
		let entity = NSEntityDescription.entityForName("CIElement", inManagedObjectContext: context)!
		self.init(entity: entity, insertIntoManagedObjectContext: context)

		if let answerChoiceIdsArray = dictionary["AnswerChoiceIds"] as? [NSDictionary]{
			let answerChoiceIdsSet = NSMutableSet()
			for dic in answerChoiceIdsArray{
				let value = CIAnswerChoiceId(fromDictionary: dic, context:context)
				answerChoiceIdsSet.addObject(value)
			}
			answerChoiceIds = answerChoiceIdsSet
		}
		if let answerSetData = dictionary["AnswerSet"] as? NSDictionary{
			answerSet = CIAnswerSet(fromDictionary: answerSetData, context:context)
		}
		if let customerIdValue = dictionary["CustomerId"] as? Int{
			customerId = customerIdValue
		}
		if let externalIdValue = dictionary["ExternalId"] as? String{
			externalId = externalIdValue
		}
		if let idValue = dictionary["Id"] as? String{
			identifier = idValue
		}
		if let internalIdValue = dictionary["InternalId"] as? String{
			internalId = internalIdValue
		}
		if let questionElementStringData = dictionary["QuestionElementString"] as? NSDictionary{
			questionElementString = CIDisplayBlock(fromDictionary: questionElementStringData, context:context)
		}
		if let textData = dictionary["Text"] as? NSDictionary{
			text = CIDisplayBlock(fromDictionary: textData, context:context)
		}
		
		if let mediaData = dictionary["Media"] as? NSDictionary {
			
			let mediaType = dictionary["MediaType"] as? String
			media = CIMedia(withType: mediaType, fromDictionary: mediaData, inContext: context)
		}

		if let typeValue = dictionary["Type"] as? String{
			type = typeValue
		}
        
        if let typeValue = dictionary["AssessmentType"] as? String{
            assessmentType = typeValue
        }
		
		name = dictionary["Name"] as? String
		
		if let measurementTypeName = dictionary["MeasurementType"] as? NSString {
			
			if let type = measurementTypeFromAPIName(measurementTypeName as String) {
				measurementType = NSNumber(int: type.rawValue)
			}
            
		}
        else if let measurementTypeName = dictionary["MeasurementType"] as? NSNumber
        {
            measurementType = measurementTypeName
        }
	}
	
	private func measurementTypeFromAPIName(name: String) -> CIMeasurementType? {
		
		var type: CIMeasurementType?
		
		switch name {
		
			case "BloodPressure":
				type = CIMeasurementTypeBloodPressure
			case "Question":
				type = CIMeasurementTypeQuestion
			case "BloodGlucose":
				type = CIMeasurementTypeBloodSugar
			case "Weight":
				type = CIMeasurementTypeWeight
			case "OxygenSaturation":
				type = CIMeasurementTypeOxygen
			case "PeakFlow":
				type = CIMeasurementTypePeakFlow
			case "Temperature":
				type = CIMeasurementTypeTemperature
			case "Pedometer":
				type = CIMeasurementTypePedometer
			default:
				// default to none to avoid crashing for unsupported types...
				type = CIMeasurementTypeNone
		}
		
		return type
	}
	
	/**
	* Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
	*/
	func toDictionary() -> NSDictionary
	{
		let dictionary = NSMutableDictionary()

		if answerChoiceIds != nil{
			var dictionaryElements = [NSDictionary]()
			for answerChoiceIdsElement in answerChoiceIds {
				dictionaryElements.append(answerChoiceIdsElement.toDictionary())
			}
			dictionary["AnswerChoiceIds"] = dictionaryElements
		}
		if answerSet != nil{
			dictionary["AnswerSet"] = answerSet!.toDictionary()
		}
		dictionary["CustomerId"] = customerId
		if externalId != nil{
			dictionary["ExternalId"] = externalId
		}
		if identifier != nil{
			dictionary["Id"] = identifier
		}
		if internalId != nil{
			dictionary["InternalId"] = internalId
		}
		if questionElementString != nil{
			dictionary["QuestionElementString"] = questionElementString.toDictionary()
		}
		if let text = text {
			dictionary["Text"] = text.toDictionary()
		}
		if let media = media {
			dictionary["Media"] = media.toDictionary()
		}
		if type != nil{
			dictionary["Type"] = type
		}
        if measurementType != nil{
            dictionary["MeasurementType"] = measurementType;
        }
        
		return dictionary
	}
	
}