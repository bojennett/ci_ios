//
//  ConfigurationCoreDataManager.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/11/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


class ConfigurationCoreDataManager: NSObject {
    
    func saveAndUpdateThresholdsWithData(thresholdData :[[String:AnyObject]], complete :(success :Bool, error :NSError?) -> Void){
        
        MagicalRecord.saveWithBlock({ (context) -> Void in
            
            /*
             Logic to identify thresholds to delete
             */
            let thresholdsforpatient = CIThreshold.MR_findAllInContext(context) as! [CIThreshold]
            
            for threshold in thresholdsforpatient
            {
                threshold.isDelete = 0
            }
            // Saving context before updating isDelete
            context.MR_saveToPersistentStoreAndWait()
            
            for dictionary in thresholdData {
                
                print(dictionary)

                CIThreshold.insertOrUpdateThresholdWithDictionary(dictionary, inMOC: context)
                
            }
            
            CIThreshold.DeleteUnusedThresholds(inContext: context, completion: {
                (success:Bool ,thresholdsDeleted: [String]) ->Void in
                
                let allthresholdsDeleted = thresholdsDeleted.reduce("",combine:+)
                
            })
            
            }) { (success, error) -> Void in
                
                complete(success: error == nil, error: error)
                
        }
        
    }

}
