//
//  CIThreshold.swift
//
//
//  Created by Barath Vijayaraghavan on 12/7/16.
//
//

import Foundation
import CoreData

@objc(CIThreshold)
class CIThreshold: NSManagedObject {
    
    // Insert code here to add functionality to your managed object subclass
    
    /**
     * Instantiate the instance using the passed dictionary values to set the properties values
     */
    convenience init(fromDictionary dictionary: NSDictionary, context: NSManagedObjectContext)	{
        let entity = NSEntityDescription.entityForName("CIThreshold", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        if let alertSeverityData = dictionary["AlertSeverity"] as? NSDictionary{
            alert = CIAlert(fromDictionary: alertSeverityData, context:context)
        }
        if let customerIdValue = dictionary["CustomerId"] as? NSNumber{
            customerId = customerIdValue
        }
        if let idValue = dictionary["Id"] as? String{
            identifier = idValue
        }
        if let maxValueValue = dictionary["MaxValue"] as? NSNumber{
            maxValue = maxValueValue
        }
            /* Maximum threshold value */
        else {
            maxValue = 9999
        }
        if let minValueValue = dictionary["MinValue"] as? NSNumber{
            minValue = minValueValue
        }
            /* minimum threshold value*/
        else {
            minValue = -9999
        }
        if let nameValue = dictionary["Name"] as? String{
            name = nameValue
        }
        if let typeValue = dictionary["Type"] as? String{
            type = typeValue
        }
        if let unitValue = dictionary["Unit"] as? String{
            unit = unitValue
        }
        isDelete = 1
    }
    
    func updateWithDictionary(dictionary :NSDictionary){
        
        if let customerIdValue = dictionary["CustomerId"] as? NSNumber{
            customerId = customerIdValue
        }
        /*
         Handle NULL Values in ipad. If max value is NULL or min value is NULL set to 9999 and -9999 respectively
         */
        if let maxValueValue = dictionary["MaxValue"] as? NSNumber{
            maxValue = maxValueValue
        }
            /*Maximum threshold value */
        else {
            maxValue = 9999
        }
        
        if let minValueValue = dictionary["MinValue"] as? NSNumber{
            minValue = minValueValue
        }
            /* minimum threshold value*/
        else {
            minValue = -9999
        }
        
        if let nameValue = dictionary["Name"] as? String{
            name = nameValue
        }
        if let typeValue = dictionary["Type"] as? String{
            type = typeValue
        }
        if let unitValue = dictionary["Unit"] as? String{
            unit = unitValue
        }
        isDelete = 1
        
    }
    
    /**
     * Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
     */
    func toDictionary() -> NSDictionary
    {
        let dictionary = NSMutableDictionary()
        if alert != nil{
            dictionary["AlertSeverity"] = alert.toDictionary()
        }
        dictionary["CustomerId"] = customerId
        if identifier != nil{
            dictionary["Id"] = identifier
        }
        dictionary["MaxValue"] = maxValue
        dictionary["MinValue"] = minValue
        if name != nil{
            dictionary["Name"] = name
        }
        if type != nil{
            dictionary["Type"] = type
        }
        if unit != nil{
            dictionary["Unit"] = unit
        }
        return dictionary
    }
    
    /**
     Loads a threshold by ID
     
     - Returns: CIThreshold
     */
    static func loadThresholdById(thresholdId : String!, context: NSManagedObjectContext) -> CIThreshold? {
        let fetchRequest = NSFetchRequest()
        fetchRequest.entity = NSEntityDescription.entityForName("CIThreshold", inManagedObjectContext: context)!
        fetchRequest.predicate = NSPredicate(format: "identifier == %@", thresholdId)
        fetchRequest.fetchLimit = 1
        
        var result: CIThreshold? = nil
        do {
            let fetchResults = try context.executeFetchRequest(fetchRequest) as! [CIThreshold]
            result = fetchResults.first
        } catch let error1 as NSError {
            print("CIThreshold loadThreshold: \(error1)")
        }
        
        return result
    }
    
    static func insertOrUpdateThresholdWithDictionary(thresholdDictionary :[String:AnyObject], inMOC moc: NSManagedObjectContext) -> CIThreshold? {
        
        if let identifier = thresholdDictionary["Id"] as? String{
            
            var threshold = loadThresholdById(identifier, context: moc)
            
            if (threshold != nil){
                
                threshold?.updateWithDictionary(thresholdDictionary)
                
            }else{
                
                threshold = CIThreshold.init(fromDictionary: thresholdDictionary, context: moc)
                
            }
            
            return threshold
            
        }
        
        return nil
    }
    
    
    
    static func DeleteUnusedThresholds(inContext context:NSManagedObjectContext, completion:(success:Bool,thresholdsDeleted:[String])->Void)
    {
        let thresholdsforpatient = CIThreshold.MR_findAllInContext(context) as! [CIThreshold]
        
        let thresholdsDelete = thresholdsforpatient.filter({
            $0.isDelete != 1
        }).map({$0.name!})
        
        let thresholdstoDelete = thresholdsforpatient.filter({
            return !($0.isDelete == 1)
        })
        
        for thresholds in thresholdstoDelete {
            context.deleteObject(thresholds)
        }
        
        context.MR_saveToPersistentStoreAndWait()
        
        completion(success:true,thresholdsDeleted: thresholdsDelete)
        
    }
    
    
}
