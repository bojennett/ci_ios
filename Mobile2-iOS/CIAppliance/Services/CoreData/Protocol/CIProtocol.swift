//
//	CIProtocol.swift
//
//	Create by Joshua Ryan on 29/12/2015
//	Copyright © 2015 Productive Edge. All rights reserved.

import Foundation
import CoreData


@objc
class CIProtocol : NSManagedObject{
    
    @NSManaged var firstProtocolElementId : String!
    @NSManaged var guid : String!
    @NSManaged var isPrivate : NSNumber!
    @NSManaged var name : CIDisplayBlock!
    @NSManaged var protocolElements : NSMutableOrderedSet!
    @NSManaged var tags : NSMutableSet!
    @NSManaged var etag : String!
    
    /**
     * Instantiate the instance using the passed dictionary values to set the properties values
     */
    convenience init(fromDictionary dictionary: [String:AnyObject], context: NSManagedObjectContext) {
        let entity = NSEntityDescription.entityForName("CIProtocol", inManagedObjectContext: context)!
        self.init(entity: entity, insertIntoManagedObjectContext: context)
        
        if let idValue = dictionary["Id"] as? String{
            guid = idValue
        }
        
        self.update(fromDictionary: dictionary, context: context);
        
    }
    
    func update(fromDictionary dictionary:[String:AnyObject], context: NSManagedObjectContext){
        
        if let firstProtocolElementIdValue = dictionary["FirstProtocolElementId"] as? String{
            firstProtocolElementId = firstProtocolElementIdValue
        }
        
        if let isPrivateValue = dictionary["IsPrivate"] as? Bool{
            isPrivate = isPrivateValue
        }
        if let nameData = dictionary["Name"] as? NSDictionary{
            name = CIDisplayBlock(fromDictionary: nameData, context:context)
        }
        if let protocolElementsArray = dictionary["ProtocolElements"] as? [NSDictionary]{
            let protocolElementsSet = NSMutableOrderedSet()
            for dic in protocolElementsArray{
                let value = CIProtocolElement(fromDictionary: dic as! [String : AnyObject], context:context)
                protocolElementsSet.addObject(value)
            }
            protocolElements = protocolElementsSet
        }
        if let tagsArray = dictionary["Tags"] as? [String]{
            let tagsSet = NSMutableSet()
            for tagValue in tagsArray{
//                let value = CITag(fromValue: tagValue, context: context)
//                tagsSet.addObject(value)
            }
            tags = tagsSet
        }
        
    }
    
    /**
     Returns all the available property values in the form of NSDictionary object where the key is the approperiate json key and the value is the value of the corresponding property
     */
    func toDictionary() -> NSDictionary
    {
        let dictionary = NSMutableDictionary()
        if firstProtocolElementId != nil{
            dictionary["FirstProtocolElementId"] = firstProtocolElementId
        }
        if guid != nil{
            dictionary["Id"] = guid
        }
        dictionary["IsPrivate"] = isPrivate
        if name != nil{
            dictionary["Name"] = name.toDictionary()
        }
        if protocolElements != nil{
            var dictionaryElements = [NSDictionary]()
            for protocolElementsElement in protocolElements {
                dictionaryElements.append(protocolElementsElement.toDictionary())
            }
            dictionary["ProtocolElements"] = dictionaryElements
        }
        if tags != nil{
            var tagValues = [String]()
            for tagsElement in tags {
                tagValues.append(tagsElement.value)
            }
            dictionary["Tags"] = tagValues
        }
        return dictionary
    }
    
    /**
     Loads a protocol by ID
     
     - Returns: CIProtocol
     */
    static func loadProtocolById(protocolId : String!, context: NSManagedObjectContext) -> CIProtocol? {
        let fetchRequest = NSFetchRequest()
        fetchRequest.entity = NSEntityDescription.entityForName("CIProtocol", inManagedObjectContext: context)!
        fetchRequest.predicate = NSPredicate(format: "identifier == %@", protocolId)
        fetchRequest.fetchLimit = 1
        
        var result: CIProtocol? = nil
        do {
            let fetchResults = try context.executeFetchRequest(fetchRequest) as! [CIProtocol]
            result = fetchResults.first
        } catch let error1 as NSError {
            print("CIProtocol loadProtocol: \(error1.description)")
        }catch {
            print("i dunno")
        }

        
        return result
    }
    
    // TODO: Branch logic to move to Interactor....
    
    /**
     Finds the next question in the protocol from a selection question answer.
     
     - Parameter protocolElementId: The protocolElementId of the current session element
     - Parameter selectedAnswerId: The (optional) ID of the selected Answer
     
     - Returns: the next question in the protocol
     */
    func nextQuestionFromSelection(protocolElementId:String!, selectedAnswerId:String!) -> CIProtocolElement? {
        
        var nextProtocolElementId : String?
        
        if let currentElement : CIProtocolElement? = elementByProtocolElementId(protocolElementId) {
            
            // Default progression
            nextProtocolElementId = currentElement?.nextProtocolElementId
            
            // Check for defined branches
            if selectedAnswerId != nil {
                
                let branches = NSSet(set:currentElement!.branches!)
                let predicate = NSPredicate(format:"ANY conditions.conditionOperator == 'Equals' "
                    + "AND ANY conditions.operand == 'SelectionAnswerChoice' "
                    + "AND ANY conditions.value == %@ "
                    + "AND nextProtocolElementId != nil",
                                            argumentArray:[selectedAnswerId])
                
                let hits = branches.filteredSetUsingPredicate(predicate)
                if let branch = hits.first as! CIBranch? {
                    nextProtocolElementId = branch.nextProtocolElementId
                }
            }
        }
        
        // TODO: Throw exception for invalid IDs?
        
        return elementByProtocolElementId(nextProtocolElementId)
    }
    
    /**
     Finds the next question in the protocol from a Scale question value.
     
     - Parameter inputQuestionId: The protocolElementId of the current session element
     - Parameter selectedValue: The selected value of a range
     
     - Returns: the next question in the protocol
     */
    func nextQuestionFromRangeValue(inputQuestionId: String!, selectedValue: Int!) -> CIProtocolElement? {
        var currentQuestionId = inputQuestionId
        
        if currentQuestionId == nil {
            currentQuestionId = firstProtocolElementId
        }
        
        var nextProtocolElementId : String?
        
        let currentElement : CIProtocolElement? = elementByProtocolElementId(currentQuestionId)
        
        // TODO: Theshold based branching logic?
        
        if (nextProtocolElementId == nil) {
            nextProtocolElementId = currentElement!.nextProtocolElementId
        }
        
        // TODO: Throw exception for invalid IDs?
        
        return elementByProtocolElementId(nextProtocolElementId)
    }
    
    
    /**
     Finds the next question in the protocol from a Scale question value.
     
     - Parameter inputQuestionId: The protocolElementId of the current session element
     - Parameter selectedValue: The selected value of a range
     
     - Returns: the next question in the protocol
     */
    func nextQuestionFromRangeValueWithNumericInput
        (inputQuestionId: String!, selectedValue: NSNumber) -> CIProtocolElement? {
     
        var currentQuestionId = inputQuestionId
        
        if currentQuestionId == nil {
            currentQuestionId = firstProtocolElementId
        }
        
        // TODO: Theshold based branching logic?
        let protocolelement =  self.nextQuestionForProtocolElementIdWithNumericorScale(inputQuestionId,value: selectedValue.floatValue)
        
  //      let alertseverity = riskingWithNumericorScale(inputQuestionId,value: selectedValue.floatValue)
        
        // TODO: Throw exception for invalid IDs?
        
        return elementByProtocolElementId(protocolelement?.identifier)

    }
    
    
    /**
     Finds the next question in the protocol from a Scale question value.
     
     - Parameter inputQuestionId: The protocolElementId of the current session element
     - Parameter selectedValue: The selected value of a range
     
     - Returns: the next question in the protocol
     */
    func alertseverityfromNumericorScale (inputQuestionId: String!, selectedValue: NSNumber) -> CIAlert? {
        
        let alertseverity = riskingWithNumericorScale(inputQuestionId,value: selectedValue.floatValue)
        print("severity + \(alertseverity)")
        return alertseverity
        
    }


    
    /**
     Finds the next question in the protocol for a linear travcersal of protocol
     
     - Parameter inputQuestionId: The protocolElementId of the current session element
     
     - Returns: the next question in the protocol
     */
    func nextDefaultQuestion(inputQuestionId: String!) -> CIProtocolElement? {
        var nextProtocolElementId : String?
        
        if let currentElement : CIProtocolElement? = elementByProtocolElementId(inputQuestionId) {
            nextProtocolElementId = currentElement!.nextProtocolElementId
        }
        
        return elementByProtocolElementId(nextProtocolElementId)
    }
    
    
    func checkBranchCondition(condition: CICondition!, measurement: CIMeasurement, severity: NSNumber,conditionalPredicate:String) -> Bool {
        
        var conditionMet = false
        
        // Get threshold value of type condition.operand
        let query = "(name = %@)"
        let params = [condition.operand]
        var predicate = NSPredicate(format:query, argumentArray:params)
        /*
         Predicate is set as conditional predicate only in case of BP. This function is entered only when systolic or diastolic has a threshold set. When both are set it follows a different workflow
         */
        if conditionalPredicate.containsString("BloodPressure")
        {
            predicate = NSPredicate(format:query, argumentArray:[conditionalPredicate])
        }
        
        if let thresholds = CIThreshold.MR_findAllSortedBy("alert.severityValue", ascending: false, withPredicate: predicate) {
            
            for threshold in thresholds as! [CIThreshold] {
                
                var limit:Float = 0.0
                var decimalPlaces:Int = 1
                
                if condition.value.hasSuffix("LowerLimit") {
                    limit = threshold.minValue.floatValue
                }
                else {
                    limit = threshold.maxValue.floatValue
                }
                
                var value:Float = 0.0
                
                if let values = measurement.values {
                    
                    for valueItem in values {
                        
                        if let valueItem = valueItem as? CIMeasurementValue {
                            
                            if let typeId = valueItem.typeId {
                                
                                let valueType = CIMeasurementValueType(rawValue: typeId.unsignedIntValue)
                                let valueName = MeasurementNetworkManager.measurementValueAPINameForType(valueType)
                                decimalPlaces = self.decimalPlacesForMeasurementType(valueType)
                                /*
                                 Condition entered for all cases except BP
                                 */
                                if condition.operand.containsString(valueName) {
                                    if let valueItemValue = valueItem.value {
                                        value = valueItemValue.floatValue
                                    }
                                }
                                /*
                                 Condition entered only for BP
                                 */
                                if let valueItemValue = valueItem.value {
                                    
                                    if valueType == CIMeasurementValueTypeSystolic && conditionalPredicate == "SystolicBloodPressure"{
                                        value = valueItemValue.floatValue
                                    }
                                    else if valueType == CIMeasurementValueTypeDiastolic && conditionalPredicate == "DiastolicBloodPressure"{
                                        value = valueItemValue.floatValue
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Currently we don't try to make any assumptions and ignore the comparison if the serverities don't match
                
                // WCJ - why do we clip all values to 1 decimal place?
//                let numberInt = Int(value * 10.0)
//                let roundedvalue = Float(numberInt)/10.0
//                value = roundedvalue

                // WCJ - clip both limit and value to 2 decimal places
                let originalValue: NSDecimalNumber = NSDecimalNumber(float:value)
                let originalLimit: NSDecimalNumber = NSDecimalNumber(float:limit)
                let handler = NSDecimalNumberHandler(roundingMode: NSRoundingMode.RoundBankers, scale: Int16(decimalPlaces), raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false)
                let nuValue = originalValue.decimalNumberByRoundingAccordingToBehavior(handler)
                let nuLimit = originalLimit.decimalNumberByRoundingAccordingToBehavior(handler)
                value = nuValue.floatValue
                limit = nuLimit.floatValue
                
                
//                let valuex100Int = Int(value * 100.0)
//                let limitx100Int:Int = Int(limit * 100.0)
//
//                let roundedValue = Float(valuex100Int)/100.0
//                let roundedLimit = Float(limitx100Int)/100.0
//
//                let truncx100Value = floor(Float(valuex100Int))
//                let truncx100Limit = floor(Float(limitx100Int))
//
//                let truncvalue = truncx100Value/100.0
//                value = roundedValue
//
//                let truncLimit = truncx100Limit/100.0
//                limit = roundedLimit

                if severity.integerValue > 0
                {
                    if threshold.alert.severityValue.integerValue == severity.integerValue {
                        // Check conditions against threashold value.
                        conditionMet = checkConditionValue(condition.conditionOperator, value: value, limit: limit)
                        //conditionMet = checkConditionValue(condition.conditionOperator, value: valuex100Int, limit: limitx100Int)
                    }
                }
                    // The case when severity is 0
                else
                {
                    // Check conditions against threashold value.
                    conditionMet = checkConditionValue(condition.conditionOperator, value: value, limit: limit)
                    //conditionMet = checkConditionValue(condition.conditionOperator, value: valuex100Int, limit: limitx100Int)
                }
            }
        }
        
        return conditionMet
    }
    
    
    /*
     A function that branches only for numeric and scale questions
     */
    
    func checkBranchingforNumericandScale(condition: CICondition!, value:Float, severity: NSNumber,conditionalPredicate:String) -> Bool {
        
        var conditionMet = false
        
        var limit:String = ""
        
        if condition.value.hasSuffix("LowerLimit") {
            limit = condition.value
        }
        else {
            limit = condition.value
        }
        
        if severity.integerValue > 0
        {
            // Check conditions against threashold value.
            conditionMet = checkConditionValue(condition.conditionOperator, value: Float(value), limit: Float(limit)!)
        }
            // The case when severity is 0
        else
        {
            // Check conditions against threashold value.
            conditionMet = checkConditionValue(condition.conditionOperator, value: Float(value), limit: Float(limit)!)
        }
        
        return conditionMet
    }
    
    /*
     A function that calculates whether the value entered in numeric or scale exists in between the conditional values
     */

    func checkRiskingforNumericandScale(condition: [CICondition], value:Float, severity: NSNumber,conditionalPredicate:String) -> Bool {
        
        let firstLimit = Float((condition.first?.value)!)
        let secondlimit = Float((condition.last?.value)!)

        let firstValue: NSDecimalNumber = NSDecimalNumber(float:firstLimit!)
        let secondvalue: NSDecimalNumber = NSDecimalNumber(float:secondlimit!)
        let decimalPlaces:Int = 3

        let handler = NSDecimalNumberHandler(roundingMode: NSRoundingMode.RoundBankers, scale: Int16(decimalPlaces), raiseOnExactness: false, raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false)
        let FValue = firstValue.decimalNumberByRoundingAccordingToBehavior(handler)
        let Svalue = secondvalue.decimalNumberByRoundingAccordingToBehavior(handler)
        let firstlimit = FValue.floatValue
        let secondLimit = Svalue.floatValue
        
        let higherLimit = firstlimit > secondLimit ? firstlimit:secondLimit
        let lowerLimit = firstlimit < secondLimit ? firstlimit:secondLimit
        
        if value >= lowerLimit && value <= higherLimit {
            return true
        }
        else{
            return false
        }
    }

    /**
     Finds the next question in the protocol from a Measurement question value.
     
     - Parameter protocolElementId: The protocolElementId of the current session element
     - Parameter measurement: The entered measurement
     
     - Returns: the next question in the protocol
     */
    //    func nextQuestionForProtocolElementId(protocolElementId: String, measurement: CIMeasurement?) -> CIProtocolElement? {
    //
    //        /*
    //         Measurement is optional, because patient can choose to skip it; still we should post it to the service, as an empty array or something...?
    //         */
    //        let currentElement : CIProtocolElement? = elementByProtocolElementId(protocolElementId)
    //
    //        // Default to linear the path through questions
    //        var nextProtocolElementId = currentElement!.nextProtocolElementId
    //        var lastBranchSeverity = -1
    //
    //        // Check each branch for optional paths beased on submitted value(s)
    //        mainloop: for branch in currentElement!.branches {
    //            let branch = branch as! CIBranch
    //            let severity = CIAlert.MR_findFirstByAttribute("alertSeverityId", withValue:branch.thresholdAlertSeverityId)
    //            var missedCondition = false
    //            //var currentSeverity = -1
    //            var higherSeverity = false
    //
    //            if let measurement = measurement,
    //                let severity = severity {
    //                // Check all conditions in branch. Measurement conditions are AND.
    //                // R G and Y values
    //                branchLoop1: for conditionItem in branch.conditions {
    //                    if let condition = conditionItem as? CICondition {
    //
    //                        if condition.operand == "BloodPressure" {
    //                            if !checkBPBranchCondition(condition, measurement:measurement, severity:severity.severityValue) {
    //                                missedCondition = true
    //                            } else {
    //                                //currentSeverity = severity.severityValue.integerValue
    //                                higherSeverity = (severity.severityValue.integerValue > lastBranchSeverity)
    //                                break branchLoop1
    //                            }
    //                        } else if !checkBranchCondition(condition, measurement:measurement, severity:severity.severityValue,conditionalPredicate:""){
    //                            missedCondition = true
    //                        } else {
    //                            //currentSeverity = severity.severityValue.integerValue
    //                            higherSeverity = (severity.severityValue.integerValue > lastBranchSeverity)
    //                            break branchLoop1
    //                        }
    //                    }
    //                }
    //                if !missedCondition {
    //                    lastBranchSeverity = severity.severityValue.integerValue
    //                }
    //            }
    //                // Test code for High low measurement
    //            else if let measurement = measurement
    //            {
    //                higherSeverity = true   // don't need to measure priority if severity is nil
    //
    //                // in the for loop above, the items are processed in order of severity
    //                // in this loop, the items need to be sorted by 'value' in order to have the branching work consistently and correctly
    //                let unsortedArray = branch.conditions.allObjects as! [CICondition]
    //                let sortedArray = unsortedArray.sort{ $0.value < $1.value }
    //                branchLoop2: for conditionItem in sortedArray
    //                {
    //                    if let condition = conditionItem as CICondition?
    //                    {
    //                        if condition.operand == "BloodPressure" {
    //                            if !checkBPBranchCondition(condition, measurement:measurement, severity:0) {
    //                                // WCJ
    //                                missedCondition = true
    //                            } else {
    //                                //   break branchLoop2
    //                            }
    //                        } else if !checkBranchCondition(condition, measurement:measurement, severity:0,conditionalPredicate:"") {
    //                            missedCondition = true
    //                        } else {
    //                            // break branchLoop2
    //                        }
    //                    }
    //                }
    //            }
    //            /*
    //             We only follow a branch if no conditions were missed and this branch's severity is
    //             higher than that of any previously chosen branches.
    //             */
    //            if !missedCondition && higherSeverity {
    //                //if !missedCondition && currentSeverity > lastBranchSeverity {
    //                nextProtocolElementId = branch.nextProtocolElementId
    //                //lastBranchSeverity = severity.severityValue.integerValue
    //                break mainloop
    //            }
    //        }
    //
    //        let nextProtocolElement = elementByProtocolElementId(nextProtocolElementId)
    //
    //        return nextProtocolElement
    //    }
    
    func nextQuestionForProtocolElementId(protocolElementId: String, measurement: CIMeasurement?) -> CIProtocolElement? {
        
        /*
         Measurement is optional, because patient can choose to skip it; still we should post it to the service, as an empty array or something...?
         */
        let currentElement : CIProtocolElement? = elementByProtocolElementId(protocolElementId)
        
        // Default to linear the path through questions
        var nextProtocolElementId = currentElement!.nextProtocolElementId
        var lastBranchSeverity = -1
        // Check each branch for optional paths beased on submitted value(s)
        mainloop: for branch in currentElement!.branches! {
            let branch = branch as! CIBranch
            var missedCondition = false
            var higherSeverity = false
            var highlow = false

            if branch.thresholdAlertSeverityId == nil {
                print("High Low branch")
                // Test code for High low measurement
                if let measurement = measurement
                {

                    higherSeverity = true   // don't need to measure priority if severity is nil
                    highlow = true          // in the for loop above, the items are processed in order of severity
                    // in this loop, the items need to be sorted by 'value' in order to have the branching work consistently and correctly
                    let unsortedArray = branch.conditions.allObjects as! [CICondition]
                    let sortedArray = unsortedArray.sort{ $0.value < $1.value }
                    branchLoop2: for conditionItem in sortedArray
                    {
                        if let condition = conditionItem as CICondition?
                        {
                            if condition.operand == "BloodPressure" {
                                if !checkBPBranchCondition(condition, measurement:measurement, severity:0) {
                                    // WCJ
                                    missedCondition = true
                                } else {
                                    //   break branchLoop2
                                }
                            } else if !checkBranchCondition(condition, measurement:measurement, severity:0,conditionalPredicate:"") {
                                missedCondition = true
                            } else {
                                // break branchLoop2
                            }
                        }
                    }
                }

            }
            else
            {
            let severity = CIAlert.MR_findFirstByAttribute("alertSeverityId", withValue:branch.thresholdAlertSeverityId)
            var missedCondition = false
            var currentSeverity = -1
            higherSeverity = false
            highlow = false
            if let measurement = measurement,
                let severity = severity {
                // Check all conditions in branch. Measurement conditions are AND.
                // R G and Y values
                branchLoop1: for conditionItem in branch.conditions {
                    if let condition = conditionItem as? CICondition {
                        
                        if condition.operand == "BloodPressure" {
                            if !checkBPBranchCondition(condition, measurement:measurement, severity:severity.severityValue) {
                                missedCondition = true
                            } else {
                                higherSeverity = (severity.severityValue.integerValue > lastBranchSeverity)
                                break branchLoop1
                            }
                        } else if !checkBranchCondition(condition, measurement:measurement, severity:severity.severityValue,conditionalPredicate:""){
                            missedCondition = true
                        } else {
                            higherSeverity = (severity.severityValue.integerValue > lastBranchSeverity)
                            break branchLoop1
                        }
                    }
                }
                if !missedCondition {
                    lastBranchSeverity = severity.severityValue.integerValue
                }
            }
            }            /*
             We only follow a branch if no conditions were missed and this branch's severity is
             higher than that of any previously chosen branches.
             */
            if !missedCondition && higherSeverity {
                //if !missedCondition && currentSeverity > lastBranchSeverity {
                nextProtocolElementId = branch.nextProtocolElementId
                //lastBranchSeverity = severity.severityValue.integerValue
                if highlow == true
                {
                    break mainloop
                }
            }
        }
        
        let nextProtocolElement = elementByProtocolElementId(nextProtocolElementId)
        
        return nextProtocolElement
    }
    
//    private func checkConditionValue(op:String!, value:Float, limit:Float) -> Bool {
//        var conditionMet = true
//        
//        switch op {
//        case "Equals":
//            if value != limit {
//                conditionMet = false
//            }
//            
//        case "LessThan":
//            if value >= limit {
//                conditionMet = false
//            }
//            
//        case "EqLessThan":
//            if value > limit {
//                conditionMet = false
//            }
//            
//        case "GreaterThan":
//            if value <= limit {
//                conditionMet = false
//            }
//            
//        case "EqGreaterThan":
//            if value < limit {
//                conditionMet = false
//            }
//            
//        default:
//            // Unsupported operator
//            conditionMet = false
//        }
//        
//        return conditionMet
//    }
//    
//    
    private func checkConditionValue <T: Comparable> (op:String!, value:T, limit:T) -> Bool {
        var conditionMet = true
        
        switch op {
        case "Equals":
            if value != limit {
                conditionMet = false
            }
            
        case "LessThan":
            if value >= limit {
                conditionMet = false
            }
            
        case "EqLessThan":
            if value > limit {
                conditionMet = false
            }
            
        case "GreaterThan":
            if value <= limit {
                conditionMet = false
            }
            
        case "EqGreaterThan":
            if value < limit {
                conditionMet = false
            }
            
        default:
            // Unsupported operator
            conditionMet = false
        }
        
        return conditionMet
    }
    
    
    func checkBPBranchCondition(condition: CICondition!, measurement: CIMeasurement, severity: NSNumber) -> Bool {
        
        let sysPredicate = NSPredicate(format:"(name = %@)", "SystolicBloodPressure")
        let disPredicate = NSPredicate(format:"(name = %@)", "DiastolicBloodPressure")
        
        let sysThresholds = CIThreshold.MR_findAllSortedBy("alert.severityValue", ascending: false, withPredicate: sysPredicate)
        let disThresholds = CIThreshold.MR_findAllSortedBy("alert.severityValue", ascending: false, withPredicate:disPredicate)
        
        if (sysThresholds!.count > 0 && disThresholds!.count > 0)
        {
            
            for (sysThreshold, disThreshold) in zip(sysThresholds! as [NSManagedObject], disThresholds! as [NSManagedObject]) {
                
                let sysThreshold = sysThreshold as! CIThreshold
                let disThreshold = disThreshold as! CIThreshold
                
                if severity.integerValue > 0{
                    
//                    if sysThreshold.alert.severityValue != disThreshold.alert.severityValue {
//                        print ("ALERT: Threshold severity skewed for \(sysThreshold) and \(disThreshold)")
//                        break
//                    }
                    
                }
                
                var sysLimit:Float = 0.0
                var disLimit:Float = 0.0
                
                if condition.value.hasSuffix("LowerLimit") {
                    
                    sysLimit = sysThreshold.minValue.floatValue
                    disLimit = disThreshold.minValue.floatValue
                } else { // HigherLimit
                    
                    sysLimit = sysThreshold.maxValue.floatValue
                    disLimit = disThreshold.maxValue.floatValue
                }
                
                var sysValue:Float = 0.0
                var disValue:Float = 0.0
                
                if let values = measurement.values {
                    
                    for valueItem in values {
                        
                        if let valueItem = valueItem as? CIMeasurementValue {
                            
                            if let typeId = valueItem.typeId {
                                
                                let valueType = CIMeasurementValueType(rawValue: typeId.unsignedIntValue)
                                
                                if let valueItemValue = valueItem.value {
                                    
                                    if valueType == CIMeasurementValueTypeSystolic {
                                        sysValue = valueItemValue.floatValue
                                    }
                                    else if valueType == CIMeasurementValueTypeDiastolic {
                                        disValue = valueItemValue.floatValue
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Currently we don't try to make any assumptions and ignore the comparison if the serverities don't match
                if severity.integerValue > 0
                {
                    if sysThreshold.alert.severityValue.integerValue == severity.integerValue {
                        
                        let sysHit = checkConditionValue(condition.conditionOperator, value: sysValue, limit: sysLimit)
                        let disHit = checkConditionValue(condition.conditionOperator, value: disValue, limit: disLimit)
                        
                        let isOr = isBPOrCondition(condition)
                        return (isOr && (sysHit || disHit)) || (!isOr && sysHit && disHit)
                    }
                }
                    // The case when severity is 0
                else
                {
                    let sysHit = checkConditionValue(condition.conditionOperator, value: sysValue, limit: sysLimit)
                    let disHit = checkConditionValue(condition.conditionOperator, value: disValue, limit: disLimit)
                    
                    let isOr = isBPOrCondition(condition)
                    return (isOr && (sysHit || disHit)) || (!isOr && sysHit && disHit)
                    
                }
            }
        }
            /*
             Only systolic thresholds are set
             */
        else if sysThresholds!.count > 0
        {
            let conditionReturn =  checkBranchCondition(condition, measurement: measurement, severity: ((severity.integerValue > 0) ? severity.integerValue : 0),conditionalPredicate: "SystolicBloodPressure")
            
            return conditionReturn
        }
            /*
             Only diastolic thresholds are set
             */
        else if disThresholds!.count > 0
        {
            let conditionReturn = checkBranchCondition(condition, measurement: measurement, severity: (severity.integerValue > 0) ? severity.integerValue : 0, conditionalPredicate: "DiastolicBloodPressure" )
            
            return conditionReturn
        }
        
        return false
    }
    
    
    func isBPOrCondition(condition: CICondition!) -> Bool {
        let greater = condition.conditionOperator.containsString("Greater")
        let higher = condition.value.containsString("HigherLimit")
        return (greater && higher) || (!greater && !higher)
    }
    
    func elementByProtocolElementId(protcolElementId:String?) -> CIProtocolElement? {
        var result : CIProtocolElement?
        let elementSet = protocolElements
        for item in elementSet {
            if let element = item as? CIProtocolElement {
                if element.identifier == protcolElementId {
                    result = element
                }
            }
        }
        
        return result 
    }
    
    /**
     Finds the first question in the protocol.
     
     - Returns: the first question in the protocol
     */
    func firstQuestion() -> CIProtocolElement? {
        
        if let result : CIProtocolElement = elementByProtocolElementId(firstProtocolElementId) {
            
            return result
        } else if let elementSet = protocolElements {
            
            return elementSet.firstObject as? CIProtocolElement
        }
        
        return nil
    }
    
    func decimalPlacesForMeasurementType(type: CIMeasurementValueType) -> Int {
        
        var places: Int
        var segIndex: Int
        
        switch(type) {
//        case CIMeasurementValueTypeOxygen:
//        case CIMeasurementValueTypePulse:
//        case CIMeasurementValueTypeSystolic:
//        case CIMeasurementValueTypeDiastolic:
        case CIMeasurementValueTypeWeight:
            segIndex = self.getIndexFromKey(UOM_USERDEFAULT_KEY_WEIGHT)
            
            if (segIndex == Int(UOM_DEFAULT_UOM)) {
                places = 1
            } else {
                places = 2
            }
        case CIMeasurementValueTypeGlucose:
            segIndex = self.getIndexFromKey(UOM_USERDEFAULT_KEY_GLUCOSE)
            
            if (segIndex == Int(UOM_DEFAULT_UOM)) {
                places = 0
            } else {
                places = 1
            }
//        case CIMeasurementValueTypePeakExp:
//        case CIMeasurementValueTypeForcedExp:
        case CIMeasurementValueTypeTemperature:
            places = 1

//        case CIMeasurementValueTypeForcedVitalCap:
//        case CIMeasurementValueTypeFEV1Ratio:
//        case CIMeasurementValueTypeWalkingSteps:
//            places = 0
//        case CIMeasurementValueTypeRunningSteps:
//            places = 0
        default:
            places = 2
        }
        
        return places
    }
    
    func getIndexFromKey(keyName: String) -> Int
    {
        var segIndex: Int = 0;
        let defaults = NSUserDefaults.standardUserDefaults()
        let segment = defaults.objectForKey(keyName)
        if (segment != nil) {
            segIndex = segment!.integerValue
        }
        return segIndex;
    }
    
    
    /*
     A function that defines branching for numeric and scale question types
     We use this only to determine the next question protocol element and proceed in the session
     */
    func nextQuestionForProtocolElementIdWithNumericorScale(protocolElementId: String, value: Float?) -> CIProtocolElement? {
        
        let currentElement : CIProtocolElement? = elementByProtocolElementId(protocolElementId)
        
        var alertseverityId = ""
        // Default to linear the path through questions
        var nextProtocolElementId = currentElement!.nextProtocolElementId
        // Check each branch for optional paths beased on submitted value(s)
   
        mainloop: for branch in currentElement!.branches! {
            let branch = branch as! CIBranch

            var missedCondition = false
            if let value = value
            {
                // Check all conditions in branch. Measurement conditions are AND.
                // R G and Y values
                branchLoop1: for conditionItem in branch.conditions {
                    if let condition = conditionItem as? CICondition {
                        
                        if !checkBranchingforNumericandScale(condition, value: value, severity:0, conditionalPredicate: ""){
                            missedCondition = true
                        }
                    }
                }
            }
            /*
             We only follow a branch if no conditions were missed and this branch's severity is
             higher than that of any previously chosen branches.
             */
            if !missedCondition {
                //if !missedCondition && currentSeverity > lastBranchSeverity {
                nextProtocolElementId = branch.nextProtocolElementId
            }
        }
        
        
        //Calculate risking for
        
        let nextProtocolElement = elementByProtocolElementId(nextProtocolElementId)
        
        return nextProtocolElement
    }

    
    /*
     A function that defines risking for numeric and scale question types
     We use this only to determine the alert value to risk
     */
    func riskingWithNumericorScale(protocolElementId: String, value: Float?) -> CIAlert?{
 
        let currentElement : CIProtocolElement? = elementByProtocolElementId(protocolElementId)
        
        var alertToReturn:CIAlert?
        // Default to linear the path through questions
        
        mainloop2: for alert in (currentElement?.alerts)!
        {
            let alert = alert as! CIAlert
            
            var missedCondition = false
          
            if let value = value
            {
                // Check all conditions in branch. Measurement conditions are AND.
                // R G and Y values
                let conditions = alert.conditions.allObjects as! [CICondition]
                let sortedConditions = conditions.sort{$0.value < $1.value}
                
                        if checkRiskingforNumericandScale(sortedConditions, value: value, severity: 0, conditionalPredicate: "")
                        {
                            missedCondition = true
                        }
                  }

            if missedCondition {
                    alertToReturn = alert
            }
            
        }

        return alertToReturn

    }

}
