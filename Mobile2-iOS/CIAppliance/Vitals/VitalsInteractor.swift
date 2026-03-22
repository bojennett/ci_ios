//
//  VitalsInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/10/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

@objc(VitalsInteractor)

class VitalsInteractor : NSObject {
	
    /** Returns the current patients from web service and saves them to persistent store */
    
    func updatePatientVitals(completion: (success: Bool, errors: [NSError]?) -> Void) -> Void
    {
        
        /* Fetch IDs */
        guard let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() else {
			
			completion(success: false, errors: [NSError(domain: "", code: 0, userInfo: ["reason" : "unable to extract credentials"])])
			return
		}

		var completedRequests = 0
		var allErrors :[NSError] = []
		
		/* Async GET request for patirnt JSON */
		networkManager.requestLast6MonthsVitalsForCustomer(customerId, patientId: patientId, updateBlock: { (vitalsData, numberOfRequests ,errors) -> Void in
			
			if let errors = errors {
				allErrors += errors
			}
			
			self.persistenceManager.saveMeasurementDataToPersistentStore(vitalsData, complete: { (success, error) -> Void in
				
				if let error = error {
					allErrors.append(error)
				}
				
				completedRequests += 1
				
				if(completedRequests >= numberOfRequests){
					
					completion(success: success, errors: allErrors)
					
				}
				
				
			})
			
		}) { (successful, errors) -> Void in
				
									
		}
    }

	func saveAssessmentMedia(localPath:String, element:CIHealthSessionElement?, protocolElementId questionId:String?, fileName:String ,contentType:String, mediaType:String, context:NSManagedObjectContext!,
		complete:(CIAssessmentMedia?, success:Bool, error:NSError?) ->Void) {
			
		if let protocolElement = element {

            /* Save Locally */
			self.persistenceManager.saveAssessmentMedia(protocolElement, questionId:questionId, localPath:localPath, fileName:fileName, contentType:contentType, mediaType:mediaType, context:context, complete: {
				(media:CIAssessmentMedia?, success:Bool, error:NSError?) -> Void in
				
				if let media = media {

					complete(media, success:true, error:nil)


				} else {

					/* Couldn't even save the media locally... */
					let error =  NSError(domain: "", code: 0, userInfo: ["reason" : "Failed saving assessment media."])
					complete(nil, success:false, error:error)
				}
            })

        } else {
            
            complete(nil, success:false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "No protocolElement"]))

        }
    }
	
	func setAssessmentMedia(media:CIAssessmentMedia!, toElement element:CIHealthSessionElement!, completed:(success:Bool)->Void) {
		
		MagicalRecord.saveWithBlock({
			(context:NSManagedObjectContext!) -> Void in
			
			if let assessmentMedia = media.MR_inContext(context),
				let sessionElement = element.MR_inContext(context) {
					
					sessionElement.assessmentMedia = assessmentMedia
					
					if (!assessmentMedia.pendingPost!.boolValue) {
						
						let value = CIHealthSessionElementValue(fromMediaBucket:assessmentMedia.identifier!, context: context)
						
						sessionElement.answeredDate = NSDate()
						sessionElement.answeredTimeZone = NSTimeZone.localTimeZone().name
						
						value.ciSessionElement = sessionElement
					}
					
			} else {
				
				NSLog("Inconsistant data")
				
			}
		}, completion: { (success, error) -> Void in
			
			completed(success: success)
				
		})
		
	}
	
    /**
	 Attempt uploading assessment media
	*/
    func uploadAssessmentMedia(assessmentMedia:CIAssessmentMedia, complete:(success:Bool, error:NSError?)->Void) {
        
        /* Fetch IDs */
		guard let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() else {
			
			complete(success:false, error: NSError(domain:"", code:0, userInfo:["reason" : "Device is not activated"]))
			return
		}

		if let data = NSData(contentsOfFile:assessmentMedia.localURLPath!),
			let contentType = assessmentMedia.contentType,
			let mediaType = assessmentMedia.mediaType,
			let fileName = assessmentMedia.originalFileName,
			let tempId = assessmentMedia.identifier {
			
			let contentLength = data.length
			
			/* Create Bucket and Info for media to PUT */
			self.networkManager.createMediaBucket(customerId, patientID:patientId, fileName:fileName, contentType:contentType, contentLength:NSNumber(integer: contentLength), mediaType:mediaType,
				complete: { (assessmentMediaId, error) -> Void in
				
				/* We ignore error and only check for an Id for cases where the bucket was created
					previously but media wasn't successfully uploaded. */
				if assessmentMediaId == nil {
					
					dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)) {
						complete(success:false , error:error)
					}
					
				} else {
					
					/* Upload / PUT media file */
					self.networkManager.uploadAssessmentMedia(customerId, patientID:patientId, assessmentMediaId:assessmentMediaId!, mimeType:contentType, fileName:fileName, data:data,
						complete: { (success, error) -> Void in
							
						/* Remove the pendingPost flag from local object and replace identifier with actual media ID */
						self.persistenceManager.finalizeAssessmentMedia(tempId, newAssessmentMediaID:assessmentMediaId!,
							complete: { (success, error) -> Void in
							
								complete(success:success, error:error)
						})
						
					})

				}
				
			})

		} else {
			
			complete(success:false, error: NSError(domain:"", code:0, userInfo:["reason" : "Cant find local file"]))
			
		}
  
    }
    
    func saveMeasurementForType(measurementType :CIMeasurementType, dateCaptured :NSDate, values:[MeasurementValue], isHealthSession :Bool, isManualEntry :Bool, complete :(success :Bool, error :NSError?) -> Void) {   
        
        self.persistenceManager.saveMeasurementForType(measurementType, dateCaptured: dateCaptured, values: values, isHealthSession: isHealthSession, isManualEntry: isManualEntry, deviceInfo: nil, rawDeviceData: nil, complete: complete)
    }
    
    
    func uploadPendingMeasurements (completion: (success: Bool, uploadedMeasurementIDs: [String], errors: [NSError]) -> Void) -> Void {

        let measurements = persistenceManager.getPendingMeasurements()
        
        if measurements.count > 0 {
            
            self.tmpSubmitMeasurements(measurements, completion: { (submissionSuccess, uploadedMeasurementIDs, receivedErrors) -> Void in
				
				var success = submissionSuccess
				var errors = receivedErrors
				
                MagicalRecord.saveWithBlock({ (context) -> Void in
					
                    for measurementID in uploadedMeasurementIDs {

                        let measurement = CIMeasurement.MR_findFirstByAttribute("uid", withValue: measurementID, inContext: context)
                        measurement!.pendingPost = NSNumber(bool: false)
                    }
                    
                }, completion: { (persistenceSuccess, persistenceError) -> Void in
					
					success = success && persistenceSuccess
					
					if let error = persistenceError {
						errors.append(error)
					}

                    completion(success: success, uploadedMeasurementIDs: uploadedMeasurementIDs, errors: errors)
                })
            })
        }
		else {
			
			completion(success: true, uploadedMeasurementIDs: [], errors: [])
        }
	}
	
	/*
	Finds any existing measurements that will fulfill a current session's needs.
	*/
	func getAcceptableExistingMeasurement(measurementType:CIMeasurementType) -> CIMeasurement? {
		
     //   let defaults = NSUserDefaults.standardUserDefaults()
    //    let session = defaults.valueForKey("com.careinnovations.defaultsesssionstarted") as? String
        
        if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == false{

		if measurementType == CIMeasurementTypePedometer {
			return getYesterdaysPedometerReading()
		}
       
        }
		return nil
	}
    
    func getYesterdaysPedometerReading() -> CIMeasurement? {

		// From Vlad, only one per day allowed from device but multiple manual entry not currently considered, just consider the most recent reading for the day.
		let typePredicate = NSPredicate(format: "type == %@", NSNumber(int: CIMeasurementTypePedometer.rawValue))
    
        let startOfToday = NSCalendar.currentCalendar().startOfDayForDate(NSDate())
        let startOfYesterday = NSDate(timeInterval: -60 * 60 * 24, sinceDate: startOfToday)
        
        let datePredicate = NSPredicate(format: "dateCaptured < %@ && dateCaptured >= %@", startOfToday, startOfYesterday)
        
        let combinedPredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [typePredicate, datePredicate])
        
        let measurement = CIMeasurement.MR_findFirstWithPredicate(combinedPredicate, sortedBy:"dateCaptured", ascending:false)
        
        return measurement
    }

	/*
	TODO: Currently, vitals interactor is just a mock item that allows to transit network submission calls back and forth between CIApplianceManager and transport service. In future we need to move all the vitals-related business logic here, including persistence, from view layer and from the CIApplianceManager, where it's currenly resided
	*/
	func tmpSubmitMeasurements(measurementsDB: [CIMeasurement], completion: (success: Bool, uploadedMeasurementIDs: [String], errors: [NSError]) -> Void) -> Void {

		guard let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() else {
			
			completion(success: false, uploadedMeasurementIDs: [], errors: [NSError(domain: "com.careinnovations", code: -1, userInfo: ["reason" : "unable to retrieve credentials"])])
			return
		}
			
		/*
		Convert measurements NSManagedObjects to measurements entities
		*/
		let measurements = VitalsPersistenceManager.measurementsFromMeasurementsDB(measurementsDB)
        
		/*
		Submit measurements
		*/
		networkManager.submitMeasurements(measurements,
			forCustomerWithId: customerId,
			patientWithId: patientId,
			completion: {
				(success: Bool, uploadedMeasurements: [(Measurement, String)], errors: [NSError]) in
				
				/*
				We've received server-generated UIDs for the submitted measurements - update them in the local storage 
				*/
				VitalsPersistenceManager.updateMeasurementUIDs(uploadedMeasurements)
				
				let uploadedMeasurementIDs = uploadedMeasurements.map({return $0.1})
				completion(success: success, uploadedMeasurementIDs: uploadedMeasurementIDs, errors: errors)
		})
	}

	private let keychain = Keychain()
	private let persistenceManager = VitalsPersistenceManager()
	private let networkManager = VitalsNetworkManager()
}
