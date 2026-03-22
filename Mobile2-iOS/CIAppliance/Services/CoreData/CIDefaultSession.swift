//
//  CIDefaultSession.swift
//  
//
//  Created by Barath Vijayaraghavan on 1/25/17.
//
//

import Foundation
import CoreData


class CIDefaultSession: NSManagedObject {
    
    // Insert code here to add functionality to your managed object subclass
    
}

extension CIDefaultSession {
    
    /**
     POSTS session results to the server
     
     - Parameter patientId: The patient Id to request
     - Parameter customerId: The customer Id to use in the API call
     - Paremeter completionHandler: hander to call after completion
     */
    func postComplete(patientId: String, customerId: Int,
                      completionHandler: (success: Bool, error: NSError?)->Void) {
        
        let path = "api/" + String(customerId) + "/sessions/" + patientId
        
        let params = toDictionary()
        let identifier = objectID
        
        print("path is + \(path)")
        print("params are + \(params)")
        print("sessionID is  + \(identifier)")
        
        
        HTTPClient.sharedHTTPClient.vitalsPOST(path, parameters: params, start: nil, retry: nil,
                                               
                                               success: {
                                                
                                                (task: NSURLSessionDataTask, response: AnyObject?) -> Void in
                                                
                                                MagicalRecord.saveWithBlock( {
                                                    
                                                    (context: NSManagedObjectContext!) -> Void in
                                                    
                                                    /*
                                                     Retrieve the session
                                                     */
                                                    let _ = try? context.existingObjectWithID(identifier)
                                                    
                                                    }, completion: {
                                                        
                                                        (success, error) -> Void in
                                                        
                                                        completionHandler(success: true, error: nil)
                                                })
            },
                                               failure: {
                                                
                                                (task: NSURLSessionDataTask?, error: NSError) -> Void in
                                                
                                                if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData,
                                                    let body = NSString(data:data, encoding: NSUTF8StringEncoding) {
                                                    CLSLogv("postComplete failed for %@", getVaList([path]))
                                                    print(body);
                                                }
                                                
                                                // TODO: Do we really want to attempt resubmission? Could be broken data.
                                                completionHandler(success: false, error: error)
            }
        )
    }
    
    convenience init(targetProtocol: CIDefaultSessionProtocol, insertIntoManagedObjectContext context: NSManagedObjectContext?,identifier: String,withsessionelements:NSMutableOrderedSet, withName:String, withOrder protocolOrder:NSNumber) {
        
        let entity = NSEntityDescription.entityForName("CIDefaultSession", inManagedObjectContext: context!)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        relatedProtocol = targetProtocol
        self.identifier = identifier
        self.name = withName
        self.isExecuted = 0
        self.protocolOrder = protocolOrder
    }
    
    
    func toDictionary() -> NSDictionary {
        let dictionary = NSMutableDictionary()
        
        if identifier != nil{
            dictionary["Id"] = identifier
        }
        
        let defaultSessionProtocol = relatedProtocol//protocols![0] as? CIDefaultSessionProtocol
        
        if let protocolIdentifier = defaultSessionProtocol?.identifier {
            dictionary["ProtocolId"] = protocolIdentifier
        }
        if let protocolName = defaultSessionProtocol?.name?.text {
            dictionary["ProtocolName"] = protocolName
        }
        
        if let DSName = name{
            dictionary["name"] = DSName
        }
        
        dictionary["ProcessingType"] = "Production"
        
        var dictionaryElements = [NSDictionary]()
        
        for element in defaultSessionElements!{
            
            if let element = element as? CIDefaultSessionElement {
                /*
                 Don't post information on skipped questions, such as autofilled steps measurements.
                 */
                dictionaryElements.append(element.toDictionary())
            }
        }
        

        let defaultsessionstatevaribale = DefaultHealthSessionStateManager.sharedstateManager
        dictionary["Elements"] = dictionaryElements
        dictionary["Protocols"] = defaultsessionstatevaribale.protocols
        dictionary["StartedUtc"] = defaultsessionstatevaribale.starttime.toUtcString()
        dictionary["StartedTz"] = NSTimeZone.localTimeZone().name
        dictionary["ScheduledTz"] = NSTimeZone.localTimeZone().name
        dictionary["CompletedTz"] = NSTimeZone.localTimeZone().name
        dictionary["ScheduledUtc"] =  defaultsessionstatevaribale.starttime.toUtcString()
        let scheduledString =  defaultsessionstatevaribale.starttime.toUtcString()// as! String
        let date = NSDate.dateFromUtc(scheduledString)
        let currentDateString = NSDate().toUtcString()
        let currentUTCDate = NSDate.dateFromUtc(currentDateString)
        if  date!.compare(currentUTCDate!) == NSComparisonResult.OrderedSame || date!.compare(currentUTCDate!) == NSComparisonResult.OrderedDescending{
            let calendar = NSCalendar.currentCalendar()
            let Completeddate = calendar.dateByAddingUnit(.Second, value: 30, toDate: date!, options: [])
            dictionary["CompletedUtc"] = Completeddate!.toUtcString()
        }
        else
        {
            dictionary["CompletedUtc"] = NSDate().toUtcString()
        }
        
        
        return dictionary
    }
    
    
}