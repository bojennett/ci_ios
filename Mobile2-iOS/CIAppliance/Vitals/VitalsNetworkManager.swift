 //
//  VitalsNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/10/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class VitalsNetworkManager: NSObject {
    
    
    func requestLast6MonthsVitalsForCustomer(customerId :Int, patientId :String, updateBlock:(vitalsData :[[String: AnyObject]], numberOfRequsts :Int, errors :[NSError]?)->Void, completion: (successful :Bool, errors :[NSError]?) -> Void) ->Void {
        
        let maxResults = 100
        var errors :[NSError] = []
        
        let gregorianCal = NSCalendar.init(calendarIdentifier: NSCalendarIdentifierGregorian)
        let components = NSDateComponents()
        
        components.month = -6
        
        let startDate = gregorianCal!.dateByAddingComponents(components, toDate: NSDate(), options: NSCalendarOptions(rawValue: 0))!
        
        var allVitalsData :[[String:AnyObject]] = []
        
        
        self.requestVitalsForCustomer(customerId, patientId: patientId, startDate: startDate, offset: 0, maxLimit: maxResults, complete: { (vitalsData, hasMoreIssues, totalRequests, error) -> Void in
            
            var completedRequests = 1
            
            if let error = error {
                
                errors.append(error)
                
            }
            
            updateBlock(vitalsData: vitalsData, numberOfRequsts: totalRequests ,errors: errors)
            
            allVitalsData += vitalsData
            
			for i in 1 ..< totalRequests {
                
                self.requestVitalsForCustomer(customerId, patientId: patientId, startDate: startDate, offset: i * maxResults, maxLimit: maxResults, complete: { (vitalsData, hasMoreIssues, totalRequests, error) -> Void in
                    
                    completedRequests += 1
                    
                    if let error = error {
                        
                        errors.append(error)
                        
                    }
                    
                    allVitalsData += vitalsData
                    
                    updateBlock(vitalsData: vitalsData, numberOfRequsts: totalRequests ,errors: errors)
                    
                    if(completedRequests >= totalRequests){
                        
                        completion(successful:  errors.count == 0, errors: errors)
                        
                    }
                    
                })
                
            }
            
            if(totalRequests <= 1){
                if(completedRequests >= totalRequests){
                    completion(successful: errors.count == 0, errors: errors)
                }
            }

         })
        
    }
    
    func createMediaBucket(customerID :Int, patientID :String, fileName :String, contentType :String, contentLength: NSNumber, mediaType :String, complete: (mediaBucketID :String?, error: NSError?) -> Void) ->Void
    {
        
        let path = "api/\(customerID)/assessment-media/\(patientID)"
        
        let parameters :[String:AnyObject] = ["OriginalFileName":fileName, "ContentType":contentType, "ContentLength":contentLength, "MediaType":mediaType]
        
        httpClient.vitalsPOST(path, parameters: parameters, start: nil, retry: nil,
			
			success: { (task, result) -> Void in
				
				guard let response = result as? [String : AnyObject] else {
					
					complete(mediaBucketID: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"])) //TODO: change this later
					return
				}
				
				guard let assessmentID = response["Id"] as? String else {
					
					complete(mediaBucketID: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"])) //TODO: change this later
					return
				}
				
				complete(mediaBucketID: assessmentID, error: nil)
			},
			
			failure: {
				
				(task, error) -> Void in
				complete(mediaBucketID: nil, error: error)
		})
    }
    
    func uploadAssessmentMedia(customerID :Int, patientID :String, assessmentMediaId :String, mimeType:String, fileName :String,data :NSData, complete: (success :Bool, error: NSError?) -> Void) ->Void {
        
        let path = "api/\(customerID)/assessment-media/\(patientID)/\(assessmentMediaId)"
		
		httpClient.vitalsMultipartPUT(path, parameters: nil,
			
			constructingBodyHandler: {

				(formData: AFMultipartFormData) -> Void in
				formData.appendPartWithFileData(data, name: fileName, fileName: fileName, mimeType: mimeType)
			},
			
			start: nil,
			retry: nil,
			
			success: {
				
				(task, response) -> Void in
				complete(success: true, error: nil)
				
			},
			
			failure: {
				
				(task, error) -> Void in
				complete(success: false, error: error)
		})
		
    }
	
    func requestVitalsForCustomer(customerId :Int, patientId :String, startDate :NSDate, offset :Int, maxLimit :Int, complete: (vitalsData :[[String: AnyObject]], hasMoreVitals :Bool, totalRequests :Int, error: NSError?) -> Void) ->Void {
        
        
        
        let parameters :[String:[String:AnyObject]] = ["filter":["observedFrom":startDate.toUtcString(),"skip":offset, "take":maxLimit]]
        
        httpClient.vitalsGET("api/\(customerId)/Vitals/\(patientId)", parameters: parameters, start: nil, retry: nil,
            
            success: {
                
                (task: NSURLSessionDataTask, result: AnyObject?) -> Void in
                
                guard let response = result as? [String : AnyObject] else {
                    
                    
                    complete(vitalsData: [], hasMoreVitals: false, totalRequests: 0, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"])) //TODO: change this later
                    
                    return
                }
                
                guard let results = response["Results"] as? [[String:AnyObject]] else{
                    
                    complete(vitalsData: [], hasMoreVitals: false, totalRequests: 0, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"])) //TODO: change this later
                    
                    return
                }
                
                guard let totalVitals = response["Total"] as? NSNumber else{
                    
                    complete(vitalsData: [], hasMoreVitals: false, totalRequests: 0, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"])) //TODO: change this later
                    
                    return
                }
                
                var hasMoreVitals = false
                
                let totalRequests = (totalVitals.integerValue / maxLimit) + 1
                
                if(offset + maxLimit < totalVitals.integerValue){
                    
                    hasMoreVitals = true
                }
                
                complete(vitalsData: results, hasMoreVitals: hasMoreVitals, totalRequests: totalRequests, error: nil)
                
            },
            
            failure: {
                
                (task: NSURLSessionDataTask?, error: NSError) -> Void in
                
                complete(vitalsData: [], hasMoreVitals: false, totalRequests: 0, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"])) //TODO: change this later
                
        })
        
    }
	
	func submitMeasurements(measurements: [(Measurement, [MeasurementValue])],
		forCustomerWithId customerId: Int,
		patientWithId patientId: String,
		completion: (success: Bool, uploadedMeasurements: [(Measurement, String)], errors: [NSError]) -> Void) -> Void {
			
		measurementNetworkManager.submitMeasurements(measurements, forCustomerWithId: customerId, patientWithId: patientId, completion: completion)
	}
	
	private let measurementNetworkManager = MeasurementNetworkManager()

    private var httpClient: HTTPClient {
		
		return HTTPClient.sharedHTTPClient
	}
}
