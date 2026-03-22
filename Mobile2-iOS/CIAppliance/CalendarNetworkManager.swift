//
//  CalendarNetworkManager.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/27/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CalendarNetworkManager: NSObject {
    
    func retrieveCalendarForCustomer(customer: Int, patient: String, success: (calendarEventsWithProtocols: [(event: CalendarEvent, protocols: [String])])->Void, failure: (error: NSError)->Void) -> Void {
        
        let path = "api/\(customer)/patient/\(patient)/calendar?request.scheduledAfter=\(self.returnScheduleAfterDate())"

        HTTPClient.sharedHTTPClient.patientGET(path, parameters: nil, start: nil, retry: nil,
            
            success: {
                
                (task: NSURLSessionDataTask, response: AnyObject?) -> Void in
                
				guard let responseDictionary = response as? [String: AnyObject] else{
					
                    let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid Response"])//change this later
                    
                    failure(error: error)
                    return
                
                }
                
				guard let results = responseDictionary["Results"] as? [[String: AnyObject]] else{
					
                    let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid Response"])//change this later
                    
                    failure(error: error)
                    return
                }
				
				var calendarEventsWithProtocols: [(event: CalendarEvent, protocols: [String])] = []
				
				for result in results {

					/*
					Calendar Event
					*/
					guard let calendarEvent = CalendarEvent(networkResponse: result) else {
						continue
					}
					
					/*
					Protocol references of the Calendar Event, in specified order
					*/
					var protocols: [Int: [String]] = [:]
					
					if let protocolsData = result["Protocols"] as? [[String: AnyObject]] {
						
						var refCount = 0
						
						for protocolData in protocolsData {
							
							guard let protocolIdentifier = protocolData["ProtocolId"] as? String else {
								continue
							}
							
							let defaultOrder = refCount
							refCount += 1
							let order = protocolData["Order"] as? Int ?? defaultOrder
							
							var protocolsForOrder = protocols[order] ?? []
							protocolsForOrder.append(protocolIdentifier)
							protocols[order] = protocolsForOrder
						}
					}
					
					let orderedProtocols = protocols.sort {$0.0 < $1.0}.flatMap {$0.1}
					
					calendarEventsWithProtocols.append((calendarEvent, orderedProtocols))
				}
				
                success(calendarEventsWithProtocols: calendarEventsWithProtocols)
                
            },
            failure: {
                
                (task: NSURLSessionDataTask?, error: NSError) -> Void in

				print("calendar retrieval error: \(error)")
					
				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
						print("cal response error \(string) ")
					}
				}
				
                failure(error: error)
            }
        )
    }
    
    func returnScheduleAfterDate() -> String {
       
        let yesterday = NSCalendar.currentCalendar().dateByAddingUnit(.Hour, value: -24, toDate: NSDate(), options: [])!
        let yestedayInUTC = yesterday.toUtcString()
        let yestdayUTCDate = NSDate.dateFromUtc(yestedayInUTC)
        let components = NSCalendar.currentCalendar().components([.Day , .Month , .Year, .Hour, .Minute , .Second, .Nanosecond], fromDate: yestdayUTCDate!)
        let hour = components.hour
        let minute = components.minute
        let day = components.day
        let month = components.month
        let year = components.year
        let leadingZero = 0
        var dateStringformat:String
        
        if (hour < 10) && (minute < 10) {
            dateStringformat = "\(year)-\(month)-\(day)T\(leadingZero)\(hour):\(leadingZero)\(minute):\(10)"
        }
        else if hour < 10 {
            dateStringformat = "\(year)-\(month)-\(day)T\(leadingZero)\(hour):\(minute):\(10)"
        }
        else if minute < 10 {
            dateStringformat = "\(year)-\(month)-\(day)T\(hour):\(leadingZero)\(minute):\(10)"
        }
        else {
            dateStringformat = "\(year)-\(month)-\(day)T\(hour):\(minute):\(10)"
        }
        
        return dateStringformat
    }
    
    func retrieveDefaultSessionforCustomer(customer: Int, patient: String, success: (DefaultSessionWithProtocol: [(event: DefaultHealthSession, protocols: [String])])->Void, failure: (error: NSError)->Void) -> Void {
        
        let path = "api/\(customer)/patient/\(patient)/default-sessions"
        
        HTTPClient.sharedHTTPClient.patientGET(path, parameters: nil, start: nil, retry: nil,
                                               
             success: {
              
              (task: NSURLSessionDataTask, response: AnyObject?) -> Void in
              
              guard let responseDictionary = response as? [String: AnyObject] else{
                  
                  let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid Response"])//change this later
                  
                  failure(error: error)
                  return
                  
              }
              
              guard let results = responseDictionary["Results"] as? [[String: AnyObject]] else{
                  
                  let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid Response"])//change this later
                  
                  failure(error: error)
                  return
              }
              
              var DefaultSessionWithProtocol: [(event: DefaultHealthSession, protocols: [String])] = []
              
                for result in results {
                    
                    /*
                     Default Health Session Event
                     */
                    guard let defaultSession = DefaultHealthSession(networkResponse:result) else {
                        continue
                    }
                    
                    /*
                     Protocol references of the Calendar Event, in specified order
                     */
                    var protocols: [Int: [String]] = [:]
                    
                    // Save the protocols. Used just for sending this back to the server.
                    let protocolsWithOrder = result["Protocols"] as? [[String:AnyObject]]
                    
                    NSUserDefaults.standardUserDefaults().setObject(protocolsWithOrder, forKey: defaultSession.defaultSessionId)
                    
                    if let protocolsData = result["Protocols"] as? [[String: AnyObject]] {
                        
                        var refCount = 0
                        
                        for protocolData in protocolsData {
                            
                            guard let protocolIdentifier = protocolData["ProtocolId"] as? String else {
                                continue
                            }
                            
                            let defaultOrder = refCount
                            refCount += 1
                            let order = protocolData["Order"] as? Int ?? defaultOrder
                            
                            var protocolsForOrder = protocols[order] ?? []
                            protocolsForOrder.append(protocolIdentifier)
                            protocols[order] = protocolsForOrder
                        }
                    }
                    
                    let orderedProtocols = protocols.sort {$0.0 < $1.0}.flatMap {$0.1}
                    
                    DefaultSessionWithProtocol.append((defaultSession, orderedProtocols))
                }
              
              success(DefaultSessionWithProtocol: DefaultSessionWithProtocol)
 
          },
             failure: {
              
              (task: NSURLSessionDataTask?, error: NSError) -> Void in
              
              print("calendar retrieval error: \(error)")
              
              if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
                  if let string = String(data: data, encoding: NSASCIIStringEncoding) {
                      print("cal response error \(string) ")
                  }
              }
              
              failure(error: error)
          }
      )
  }


	func retrieveProtocols(protocolReferences: [(identifier: String, eTag: String?)], forCustomer customer: Int, completion: (changedProtocols: [Protocol])->Void) {
		
		let numberOfRequests = protocolReferences.count
		var completedRequests = 0
		var changedProtocols: [Protocol] = []
		
		guard numberOfRequests > 0 else {
			
			completion(changedProtocols: changedProtocols)
			return
		}

		for protocolReference in protocolReferences {
            
			self.retrieveProtocol(protocolReference, forCustomer: customer) {
				
				(success, changedProtocol, error) -> Void in
                
                if success {
					
					if let changedProtocol = changedProtocol {
						changedProtocols.append(changedProtocol)
					}
				}
				else {
					
					print("retrieveProtocols: \(error)")
				}
				
                completedRequests += 1
                if(completedRequests >= numberOfRequests) {
                    completion(changedProtocols: changedProtocols)
                }
            }
        }
    }
	
	private func retrieveProtocol(protocolReference: (identifier: String, eTag: String?), forCustomer customer: Int, completion: (success: Bool, changedProtocol: Protocol?, error: NSError?)->Void) {
		
        let path = "api/" + String(customer) + "/protocols/" +  protocolReference.identifier
        let parameters = ["isBrief": "false"]
		
        HTTPClient.sharedHTTPClient.healthLibraryGET(path,
                                                     parameters: parameters,
                                                     eTag: protocolReference.eTag,
                                                     start: nil,
                                                     retry: nil,
                                                     
                                                     success:
			{
				(task: NSURLSessionDataTask, response: AnyObject?) -> Void in
				
				if let result = response as? [String: AnyObject] {
					
					var eTag: String?
					
					if let httpResponse = task.response as? NSHTTPURLResponse {
						eTag = httpResponse.allHeaderFields["Etag"] as? String
					}
					
					if let changedProtocol = Protocol(networkResponse: result, eTag: eTag) {
					
						completion(success: true, changedProtocol: changedProtocol, error: nil)
					}
					else {

						let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid Response"])//change this later
						completion(success: false, changedProtocol: nil, error: error)
					}
					
                }
				else {

					let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid Response"])//change this later
					completion(success: false, changedProtocol: nil, error: error)
                }
			},
                                                     failure:
			{
                (task: NSURLSessionDataTask?, error: NSError) -> Void in
				
				let urlResponse = task?.response as? NSHTTPURLResponse
				
				if urlResponse != nil && urlResponse?.statusCode == 304 {

					completion(success: true, changedProtocol: nil, error: nil)
					
				}
				else {

					completion(success: false, changedProtocol: nil, error: error)
				}
            }
        )
    }
}
