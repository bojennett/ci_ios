//
//  VitalsPersistenceManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/11/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

/*
TODO: In future, all vitals-related persistence logic should be moved here
*/
class VitalsPersistenceManager: NSObject {
    
	/*
	This function converts database NSManagedObjects to corresponding interactor entities
	*/
	class func measurementsFromMeasurementsDB(measurementsDB: [CIMeasurement]) -> [(Measurement, [MeasurementValue])] {

		var measurements: [(Measurement, [MeasurementValue])?] = measurementsDB.map {return measurementFromMeasurementDB($0)}
		measurements = measurements.filter {$0 != nil}
		return measurements.map {return $0!}
	}
	
	class func updateMeasurementUIDs(measurementsWithUIDs: [(Measurement, String)]) {
		
		for measurementWithUID in measurementsWithUIDs {
			
			let measurement = measurementWithUID.0
			let newUID = measurementWithUID.1
			
			let persistentMeasurement = CIMeasurement.MR_findFirstByAttribute("uid", withValue: measurement.UID)
			persistentMeasurement!.uid = newUID
		}
		
		NSManagedObjectContext.MR_defaultContext().MR_saveToPersistentStoreAndWait()
	}
    
    func measurementTypeForValueNames(valueNames :[String]) -> CIMeasurementType {
        
        var measurementType = CIMeasurementTypeNone
        
        
        if (valueNames.contains("SystolicBloodPressure") ||
            valueNames.contains("DiastolicBloodPressure")){
                
                measurementType = CIMeasurementTypeBloodPressure
                
        } else if (valueNames.contains("BloodGlucose")) {
                
                measurementType = CIMeasurementTypeBloodSugar
                
        } else if (valueNames.contains("OxygenSaturation")) {
        
            measurementType = CIMeasurementTypeOxygen
        
        }else if (valueNames.contains("Temperature")) {
            
            measurementType = CIMeasurementTypeTemperature
            
        }else if (valueNames.contains("FEV1_FVC") ||
                    valueNames.contains("ForcedVitalCapacity") ||
                    valueNames.contains("ForcedExpiratoryVolume") ||
                    valueNames.contains("PeakExpiratoryFlow")) {
            
            measurementType = CIMeasurementTypePeakFlow
            
        }else if (valueNames.contains("Weight")) {
            
            measurementType = CIMeasurementTypeWeight
            
        }else if (valueNames.contains("WalkingSteps") ||
                    valueNames.contains("RunningSteps")) {
            
            measurementType = CIMeasurementTypePedometer
            
        }
        
        
        return measurementType
        
    }
    
    func measurementTypeNameIDForName(name :String!) ->CIMeasurementValueType? {
        
        if(name == "SystolicBloodPressure"){
            return CIMeasurementValueTypeSystolic
        }else if(name == "DiastolicBloodPressure"){
            return CIMeasurementValueTypeDiastolic
        }else if(name == "OxygenSaturation"){
            return CIMeasurementValueTypeOxygen
        }else if(name == "HeartRate"){
            return CIMeasurementValueTypePulse
        }else if(name == "Weight"){
            return CIMeasurementValueTypeWeight
        }else if(name == "BloodGlucose"){
            return CIMeasurementValueTypeGlucose
        }else if(name == "PeakExpiratoryFlow"){
            return CIMeasurementValueTypePeakExp
        }else if(name == "ForcedExpiratoryVolume"){
            return CIMeasurementValueTypeForcedExp
        }else if(name == "ForcedVitalCapacity"){
            return CIMeasurementValueTypeForcedVitalCap
        }else if(name == "FEV1_FVC"){
            return CIMeasurementValueTypeFEV1Ratio
        }else if(name == "Temperature"){
            return CIMeasurementValueTypeTemperature
        }else if(name == "RunningSteps"){
            return CIMeasurementValueTypeRunningSteps
        }else if(name == "WalkingSteps"){
            return CIMeasurementValueTypeWalkingSteps
        }
        
        return nil

        
    }
    
    
    func saveMeasurementDataToPersistentStore(measurementData :[[String: AnyObject]], complete:(success :Bool, error :NSError?) -> Void ) ->Void {
        
       MagicalRecord.saveWithBlock({ (localContext) -> Void in
        
        for measurementJSON in measurementData {
            
            if let measurementID = measurementJSON["Id"] as? String {
                
                
                //Fetch Exisitng Record if it exists
                var measurement = CIMeasurement.MR_findFirstByAttribute("uid", withValue: measurementID, inContext: localContext)
                
                //Create New Record if it does not exist
                if (measurement == nil){
                    
                    measurement = CIMeasurement.MR_createEntityInContext(localContext)
                    measurement!.uid = measurementID
                    measurement!.pendingPost = NSNumber(bool: false)
                }
                
                
                if let dateCaptureString = measurementJSON["ObservedUtc"] as? String {
                    
                    if let date = NSDate.dateFromUtc2(dateCaptureString) {
                        
                        measurement!.dateCaptured = date
                    }
                }
				
				if let timeZone = measurementJSON["ObservedTz"] as? String {
					
					measurement!.captureTimeZone = timeZone
				}
                
                if let deviceInfo = measurementJSON["Device"] as? [String :AnyObject] {
                    
                    do {
                        let data = try NSJSONSerialization.dataWithJSONObject(deviceInfo, options: [])
                        measurement!.deviceInfo = data
                    }catch{
                        print("Dictionary to NSData failed")
                    }
                    
                }
                
				if let rawJSON = measurementJSON["RawJson"] as? [String : AnyObject] {
					
                    do {
                        let data = try NSJSONSerialization.dataWithJSONObject(rawJSON, options: [])
                        measurement!.deviceRawData = data
                    }catch{
                        print("Dictionary to NSData failed")
                    }
                    
                }
                
                if let isManual = measurementJSON["IsAutomated"] as? NSNumber {
                    
                    measurement!.manualEntry = isManual
                    
                }
                
                if let processingTypeString = measurementJSON["ProcessingType"] as? NSNumber {
                    
                    var processingType = Measurement.ProcessingType.None.rawValue
                    
                    if (processingTypeString == "Debugging"){
                        processingType = Measurement.ProcessingType.Testing.rawValue
                    }else if (processingTypeString == "Production"){
                        processingType = Measurement.ProcessingType.Production.rawValue
                    }
                    
                    measurement!.processingType = NSNumber(unsignedShort: processingType)
                }
                
                var valueNames :[String] = []
                
                // Create Value
                if let valuesData = measurementJSON["Vitals"] as? [[String :AnyObject]] {
                    
                    for valueJSON in valuesData {
                        
                        if let valueID = valueJSON["Id"] as? String {
                            
                            var measurementValue = CIMeasurementValue.MR_findFirstByAttribute("uid", withValue: valueID, inContext: localContext)
                            
                            if (measurementValue == nil){
                                
                                measurementValue = CIMeasurementValue.MR_createEntityInContext(localContext)
                                
                                measurementValue!.uid = valueID
                            }
                            
                            //name , value, unit
                            
                            if let name = valueJSON["Name"] as? String {
          
                                
                                if let valueType = self.measurementTypeNameIDForName(name) {
                                    
                                    measurementValue!.typeId = NSNumber(unsignedInt: valueType.rawValue)
                                    
                                }
                                
                                measurementValue!.name = name
                                
                                valueNames.append(name)
                                
                            }
                            
                            
                            
                            if let value = valueJSON["Value"] as? NSNumber {
                                
                                measurementValue!.value = value
                                
                            }
                            
                            if let unit = valueJSON["Unit"] as? String {
                                
                                measurementValue!.unit = unit
                                
                            }
                            
                            measurementValue!.measurement = measurement
                            
                        }

                    }
   
                }
    
                let measurementType = self.measurementTypeForValueNames(valueNames)
                    
                measurement!.type = NSNumber(int: measurementType.rawValue)
                    
  
            }
            
        }
        
        }) { (success, error) -> Void in
            //If nothing is saved, MAgicRecord returns success false
            let isSucess = error == nil
            complete(success: isSucess, error: error)
            
            
        }

    }

	
	/** 
		Saves a new assessment media item and returns the new media item on main thread via complete block
	*/
	func saveAssessmentMedia(element:CIHealthSessionElement!, questionId:String!, localPath:String, fileName:String ,contentType:String, mediaType:String, context:NSManagedObjectContext!, complete:(media:CIAssessmentMedia?, success :Bool, error :NSError?) -> Void) {
        
        let tempID = NSUUID().UUIDString
        
        //MagicalRecord.saveWithBlock({ (context) -> Void in
			
			let localElement = element.MR_inContext(context)
            let localMedia = CIAssessmentMedia.MR_createEntityInContext(context)
            localMedia!.pendingPost = NSNumber(bool: true)
            localMedia!.mediaType = mediaType
            localMedia!.contentType = contentType
            localMedia!.localURLPath = localPath
            localMedia!.originalFileName = fileName
            localMedia!.identifier = tempID
            localMedia!.questionID = questionId
			localMedia!.healthSessionElement = localElement
			//localElement.assessmentMedia = localMedia
			localElement!.answeredDate = NSDate()
            localElement!.answeredTimeZone = NSTimeZone.localTimeZone().name

        //}) { (success, error) -> Void in
			
		//	var media:CIAssessmentMedia?
			
		//	if success {
		//		media = CIAssessmentMedia.MR_findFirstByAttribute("guid", withValue: tempID)
		//	}

            complete(media:localMedia, success:true, error:nil)
            
        //}
        
    }

	
    func finalizeAssessmentMedia(tempId:String!, newAssessmentMediaID:String!, complete:(success:Bool, error:NSError?)->Void) {

        MagicalRecord.saveWithBlock({
			(context:NSManagedObjectContext!) -> Void in
			
			if let media = CIAssessmentMedia.MR_findFirstByAttribute("identifier", withValue:tempId, inContext:context),
				let element = media.healthSessionElement?.MR_inContext(context) {
			
				let value = CIHealthSessionElementValue(fromMediaBucket:newAssessmentMediaID, context:context)
				value.ciSessionElement = element
				media.pendingPost = NSNumber(bool:false)
				media.identifier = newAssessmentMediaID

				//NSLog("finalizeAssessmentMedia session: \(media.healthSessionElement?.ciSession?.toDictionary())")
			}
			
		})
        { (_success, error) -> Void in
            
            complete(success: _success, error: error)
        }    }
    
    func saveMeasurementForType(measurementType :CIMeasurementType, dateCaptured :NSDate, values:[MeasurementValue], isHealthSession :Bool, isManualEntry :Bool, deviceInfo :NSData?, rawDeviceData :NSData?, complete :(success :Bool, error :NSError?) -> Void) {
        
        MagicalRecord.saveWithBlock({ (localContext) -> Void in
            
            let localMeasurement = CIMeasurement.MR_createEntityInContext(localContext)
            localMeasurement!.uid = NSUUID().UUIDString
            localMeasurement!.type = NSNumber(int: measurementType.rawValue)
            localMeasurement!.dateCaptured = dateCaptured
			
			let timeZone = NSTimeZone.localTimeZone().name
			localMeasurement!.captureTimeZone = timeZone
            
//            let connectionInfo = CIConnectionInfo.MR_findFirstInContext(localContext) ?? CIConnectionInfo.MR_createEntityInContext(localContext)!
			
            let processingType :Measurement.ProcessingType = .None

            localMeasurement!.processingType = NSNumber(unsignedShort: processingType.rawValue)
            
            localMeasurement!.deviceInfo = deviceInfo
            localMeasurement!.deviceRawData = rawDeviceData
            
            localMeasurement!.pendingPost = NSNumber(bool: !isHealthSession)
            localMeasurement!.manualEntry = NSNumber(bool: isManualEntry)
            
            localMeasurement!.pendingPost = NSNumber(bool: true)
            
            
                        
            for value in values{
                
                let localValue = CIMeasurementValue.MR_createEntityInContext(localContext)
                
                localValue!.measurement = localMeasurement
                
                localValue!.unit = value.unit
                localValue!.typeId = value.type
                localValue!.value = value.value
            }
            
            }) { (_success, error) -> Void in

                complete(success: _success, error: error)
		}
        
        
        
    }
	
	func getPendingMeasurements() -> [CIMeasurement] {
		
		let measurements = CIMeasurement.MR_findByAttribute("pendingPost", withValue: NSNumber(bool: true), andOrderBy: "dateCaptured", ascending: true) as! [CIMeasurement]
		
		return measurements
	}

	private class func measurementFromMeasurementDB(measurementDB: CIMeasurement) -> (Measurement, [MeasurementValue])? {

		guard

			let uid = measurementDB.uid,
			let date = measurementDB.dateCaptured,
			let timeZoneName = measurementDB.captureTimeZone,
			let timeZone = NSTimeZone(name: timeZoneName),
			let manual = measurementDB.manualEntry,
			let processingTypeNumber = measurementDB.processingType,
			let processingType = Measurement.ProcessingType(rawValue: processingTypeNumber.unsignedShortValue),
			let measurementValuesDB = measurementDB.values?.allObjects as? [CIMeasurementValue] else {
				
				return nil
		}
		
		let deviceInfo = measurementDB.deviceInfo
		let deviceRawData = measurementDB.deviceRawData
		
		let measurement = Measurement(UID: uid, date: date, timeZone: timeZone, manual: manual, processingType: processingType, deviceInfo: deviceInfo, deviceRawData: deviceRawData)

		var measurementValues: [MeasurementValue?] = measurementValuesDB.map {
			
			guard let measurementValue = measurementValueFromValueDB($0) else {
				return nil
			}
			
			return measurementValue
		}
		
		measurementValues = measurementValues.filter {
			return $0 != nil
		}

		return (measurement, measurementValues.map {return $0!})
	}
	
	private class func measurementValueFromValueDB(valueDB: CIMeasurementValue) -> MeasurementValue? {
		
		guard let type = valueDB.typeId, value = valueDB.value, unit = valueDB.unit else {
			return nil
		}

		return MeasurementValue(type: type, value: value, unit: unit)
	}
}
