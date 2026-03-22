////
////  CIProtocol+API.swift
////  CIAppliance
////
////  Created by Joshua Ryan on 1/7/16.
////  Copyright © 2016 Productive Edge, LLC. All rights reserved.
////
//
//import Foundation
//
//extension CIProtocol {
//	
//	/**
//	Pulls a protocol from the API and stores it in CoreData
//	
//	- Parameter customerId: The customer Id to use in the API call
//	- Parameter protocolId: The protocol Id to request
//	- Paremeter completionHandler: hander to call after completion
//	
//	- Returns: the NSURL session task for the API call being made
//	*/
//	static func fetchAndStoreProtocol(protocolId: String, customerId: Int, completionHandler: (CIProtocol?, error: NSError?)->Void) -> NSURLSessionDataTask? {
//		
//		let path = "api/" + String(customerId) + "/protocols/" +  protocolId
//		
//		let parameters = ["isBrief" : "false"]
//		
//		// If protocol found, check call server any way, but add If-None-Match: "eTag"
//		let currentProtocol = CIProtocol.MR_findFirstByAttribute("guid", withValue: protocolId)
//		let eTag = currentProtocol?.eTag
//		
//		let task = HTTPClient.sharedHTTPClient.healthLibraryGET(path, parameters: parameters, eTag: eTag,
//			
//			success: {
//				
//				(task: NSURLSessionDataTask, response: AnyObject?) -> Void in
//				
//				let urlResponse = task.response as! NSHTTPURLResponse
//				
//				// If response code == 304, then stick with the old verison
//				if urlResponse.statusCode == 304 {
//					completionHandler(currentProtocol, error: nil)
//				}
//					
//					// Else if response code == 200, store new version
//				else {
//					
//					[MagicalRecord.saveWithBlock({ (context) -> Void in
//						
//						if currentProtocol != nil {
//							
//							if let localProtocol = currentProtocol!.MR_inContext(context) {
//								localProtocol.MR_deleteEntity()
//							}
//						}
//						
//						let responseDict = response as? NSDictionary
//						let newProtocol = CIProtocol(fromDictionary:responseDict!, context:context)
//						
//						if let httpResponse = task.response as? NSHTTPURLResponse {
//							if let newEtag = httpResponse.allHeaderFields["Etag"] as? String {
//								newProtocol.eTag = newEtag
//
//							}
//						}
//						
//					}, completion: { (success, error) -> Void in
//						dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)) {
//							let updatedProtocol = CIProtocol.MR_findFirstByAttribute("guid", withValue: protocolId)
//							
//							completionHandler(updatedProtocol, error: error)
//						}
//					})]
//				}
//			},
//			failure: {
//				
//				(task: NSURLSessionDataTask?, error: NSError) -> Void in
//				
//				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
//					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
//						print(string)
//					}
//				}
//
//				completionHandler(nil, error: error)
//			}
//		)
//		
//		return task
//	}
//}
