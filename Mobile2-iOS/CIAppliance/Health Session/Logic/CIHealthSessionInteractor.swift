//
//  CIHealthSessionInteractor.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 2/7/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

@objc
class CIHealthSessionInteractor: NSObject {
    
    static let sharedInteractor: CIHealthSessionInteractor = {
        let sharedInteractor = CIHealthSessionInteractor()
        return sharedInteractor
    }()
    
    class func encodeWithCoder(coder: NSCoder) {
        
        /*
         Encode the interactor's state. There is no reason to encode the interactor itself, because it's implemented as shared singleton (so we won't be able to decode and set it later anyway)
         */
        let sessionID = sharedInteractor.healthSessionPersistentId?.URIRepresentation()
        coder.encodeObject(sessionID, forKey: "sharedInteractor.healthSessionPersistentId")
        
        coder.encodeObject(sharedInteractor.protocolElementId, forKey: "sharedInteractor.protocolElementId")
        coder.encodeObject(sharedInteractor.calendarEventOccurrenceId, forKey: "sharedInteractor.calendarEventOccurrenceId")
        coder.encodeObject(sharedInteractor.protocolId, forKey: "sharedInteractor.protocolId")
        coder.encodeObject(sharedInteractor.nextProtocolElementId, forKey: "sharedInteractor.nextProtocolElementId")
    }
    
    class func decodeWithCoder(coder: NSCoder) {
        
        /*
         Decode the (shared) interactor's state. REDO this. The interactor should not be implemented as a singleton (due to many reasons)
         */
        let sessionIDURL = coder.decodeObjectForKey("sharedInteractor.healthSessionPersistentId") as? NSURL
        let coordinator = NSPersistentStoreCoordinator.MR_defaultStoreCoordinator()
        var sessionID: NSManagedObjectID?
        if let sessionIDURL = sessionIDURL {
            sessionID = coordinator!.managedObjectIDForURIRepresentation(sessionIDURL)
        }
        sharedInteractor.healthSessionPersistentId = sessionID
        
        sharedInteractor.protocolElementId = coder.decodeObjectForKey("sharedInteractor.protocolElementId") as? String
        sharedInteractor.calendarEventOccurrenceId = coder.decodeObjectForKey("sharedInteractor.calendarEventOccurrenceId") as? String
        sharedInteractor.protocolId = coder.decodeObjectForKey("sharedInteractor.protocolId") as? String
        sharedInteractor.nextProtocolElementId = coder.decodeObjectForKey("sharedInteractor.nextProtocolElementId") as? String
    }
    
    var calendarEventOccurrenceId : String?
    var healthSessionPersistentId: NSManagedObjectID?//this is NOT server-generated identifier but rather CoreData-generated "objectID". We need it because we have to address a particular session event when it hasn't been posted to the server and hence hasn't had a server-based identifier yet. One minor restriction of this scheme is that the session must be stored into persistent store before it can be started here (which is currently always the case)
    var protocolId : String?
    var protocolElementId :String?
    
    /*
     The next question to nagivate to after the current question is fully complete.
     */
    var nextProtocolElementId: String?
    var totalNumberofProtocols:Int?
    var CancelledMeasurement:String!
    //	var processing : Bool = false
    
    /*
     Before adding any new states here please be noted that the receiver is participating in the State Restoration process. All the valuable receiver's states are explicitly stored, see encodeWithCoder and decodeWithCoder class methods above
     */
    
    func startSession(session:CIHealthSession) {
        
        //Make sure that the default session variables are set to false. This is a temporary fix and needs testing
//        if(NSUserDefaults.standardUserDefaults().valueForKey("com.careinnovations.defaultsesssionstarted") as? String == "true")
        self.CancelledMeasurement = "false"
        if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
        {
            self.clearDefaultsessionExecutionState()
            DefaultHealthSessionStateManager.sharedstateManager.started = "false"
        }
        self.healthSessionPersistentId = session.objectID
        self.protocolId = session.relatedProtocol?.identifier
        self.calendarEventOccurrenceId = session.calendarItem?.identifier
        var interruptedMeasurement = false
        let currentSession = session
        
        if let element = currentSession.sessionElements?.lastObject as? CIHealthSessionElement {
            
            branchcondition1:if let elementValue = element.values?.firstObject as? CIHealthSessionElementValue {
                
                if elementValue.type == "MeasurementAnswer"{
                    
                    let measurementscreen = CIHealthSessionPresenter.sharedPresenter
                    measurementscreen.relaunchFlowWithMeasurment(elementValue.measurement!)
                    
                    interruptedMeasurement = true
                    break branchcondition1
                    
                }
            }
            
        }
        
        if interruptedMeasurement == false
        {
            if let question = CIHealthSessionManager.sharedManager.getNextQuestionInSession(session, context:nil) {
                
                if session.startDate == nil {
                    
                    /*
                     Check if we are about to start the first session of the event occurrence, update its status appropriately
                     */
                    let transientStatus = CalendarEventOccurrence.Status.Transient.rawValue
                    let currentStatus = session.calendarItem!.status?.integerValue
                    
                    if currentStatus == transientStatus {
                        
                        let startedStatus = CalendarEventOccurrence.Status.Started.rawValue
                        session.calendarItem!.status = startedStatus
                        
                        CIHealthSessionManager.sharedManager.processStartedAdherence(session)
                    }
                    
                    session.startDate = NSDate()
                    session.startTimeZone = NSTimeZone.localTimeZone().name
                    
                    NSManagedObjectContext.MR_defaultContext().MR_saveToPersistentStoreAndWait()
                }
                
                self.nextProtocolElementId = question.identifier
                
            }
            else {
                CLSLogv("Inconsistent Data, no element found in startSession", getVaList([]))
                self.nextProtocolElementId = nil
            }
            
            self.progressToNextQuestion()
 
        }
    }
    
    
    /*
     Function to start a default session which follows a different flow
     */
    func startdefaultSession(session:CIDefaultSession) {
        
        self.CancelledMeasurement = "false"
        self.healthSessionPersistentId = session.objectID
        self.protocolId = session.relatedProtocol?.identifier
        self.clearDefaultsessionExecutionState()
        
        if let question = CIHealthSessionManager.sharedManager.getNextQuestionInDefaultSession(session, context:nil) {
            
            self.nextProtocolElementId = question.identifier
            
        }
        else {
            CLSLogv("Inconsistent Data, no element found in startSession", getVaList([]))
            self.nextProtocolElementId = nil
        }
        self.addinitialstatetodefaultsession(session)
        self.progressToNextQuestioninDefaultSession()
        
    }
    
    
    func skipToNextQuestion() {
        
        let context = NSManagedObjectContext.MR_defaultContext()
        if let calId = self.calendarEventOccurrenceId,
            let pId = self.protocolId,
            let localSession = CIHealthSessionManager.sharedManager.getSessionFromCalId(calId, protocolId:pId, inContext:context),
            let question = CIHealthSessionManager.sharedManager.getNextQuestionInSession(localSession, context:context) {
            
            self.nextProtocolElementId = question.identifier
            
        }
        else {
            
            CLSLogv("Inconsistent Data, no eleemnt found in skipToNextQuestion", getVaList([]))
        }
        
        self.progressToNextQuestion();
        
    }
    
    
    func handleAssesmentElement(protocolElement :CIProtocolElement){
        
        // its always stethescope
//        if protocolElement.element!.assessmentType == "Stethoscope" {
            
            CIHealthSessionPresenter.sharedPresenter.progressToStethescope(protocolElement)
        
//        }
//        else {
//            
//            //self.skipToNextQuestion()
//            if DefaultHealthSessionStateManager.sharedstateManager.started == "yes" {
//                self.skipToNextQuestionInDefaultSession(protocolElement.identifier)
//            }
//            else{
//                self.skipToNextQuestion()
//            }
//            
//        }
        
    }
    
    func skipToNextQuestionInDefaultSession(identifier:String?) ->(){
        
        let context = NSManagedObjectContext.MR_defaultContext()
        
        if let localSession = context.objectWithID(self.healthSessionPersistentId!) as? CIDefaultSession,
            let question = CIHealthSessionManager.sharedManager.getNextQuestionAfterSkippingDefaultSession(localSession, context:context,withidentifier:identifier!)
        {
            if question.identifier == identifier {
                nextProtocolElementId = nil
            }
            else
            {
                nextProtocolElementId = question.identifier
            }
        }
        else{
            
            CLSLogv("Inconsistent Data, no eleemnt found in skipToNextQuestion", getVaList([]))
            // CIHealthSessionPresenter.sharedPresenter.exitComplete()
            
        }
        self.progressToNextQuestioninDefaultSession()
    }

    
    func progressToNextQuestioninDefaultSession(){
        
        if let protocolElementId = nextProtocolElementId
        {
            self.protocolElementId = protocolElementId
            dispatch_async(dispatch_get_main_queue(), {
                
                // Ensure that entity passed to UI is on main thread context
                
                let mainContext = NSManagedObjectContext.MR_defaultContext()
                let session = mainContext.objectWithID(self.healthSessionPersistentId!) as? CIDefaultSession
                let hsProtocol = session?.relatedProtocol
                let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                let question: CIProtocolElement = (elements?.filter{$0.identifier == protocolElementId}.first)!
                
                // TODO: Could be more generic...
                if question.element!.type == "Assessment" {
                    
                    self.handleAssesmentElement(question);
                    
                }
                else {
                    
                    CIHealthSessionPresenter.sharedPresenter.progressToQuestion(question)
                    
                }
                
            })
        }
        else {
            self.protocolElementId = nil
            
            let mainContext = NSManagedObjectContext.MR_defaultContext()

            let defaultsessions = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]
            
            let sessionExecuted = defaultsessions!.filter{
                ($0.relatedProtocol?.identifier! == self.protocolId)
            }
            
            var nextSessionOrder = 0
            // Update the executed session
            for session in sessionExecuted{
                session.isExecuted = 1
                nextSessionOrder = session.protocolOrder!.intValue - 1
            }
            
            mainContext.MR_saveToPersistentStoreAndWait()

            if defaultsessions!.count == 1 {
                
                dispatch_async(dispatch_get_main_queue(), {
                    
                    let entity = DefaultHealthSessionStateManager.sharedstateManager
                    entity.started = "false"
                    entity.completed = "true"
                    
                    mainContext.MR_saveToPersistentStoreAndWait()
                    
                    CIHealthSessionPresenter.sharedPresenter.exitComplete()
                    
                })
            }
            else
            {
                // filter the session based on unexecuted IDs
                let allsessionsDefault = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]

                let session = allsessionsDefault!.filter{($0.relatedProtocol != nil && $0.protocolOrder == nextSessionOrder)}
                
                if session.count > 0 {
                    self.startdefaultSession(session.first!)
                }
                
                else
                {
                    dispatch_async(dispatch_get_main_queue(), {
                        
                        let allsessions = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]
                        let executablesessions = allsessions!.filter{ $0.relatedProtocol != nil }
                        
                        for sessions in executablesessions{
                            sessions.isExecuted = 0
                        }
                        
                        let allStateEntities = DefaultHealthSessionStateManager.sharedstateManager
                        allStateEntities.started = "false"
                        allStateEntities.completed = "true"
                        mainContext.MR_saveToPersistentStoreAndWait()
                        CIHealthSessionPresenter.sharedPresenter.exitComplete()
                        
                    })

                }
            }
        }
        
    }
    
    private func clearDefaultsessionExecutionState()
    {
        let mainContext = NSManagedObjectContext.MR_defaultContext()

        let allsessions = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]
        let executablesessions = allsessions!.filter{$0.relatedProtocol != nil}
        
        for sessions in executablesessions{
            sessions.isExecuted = 0
        }
        
        mainContext.MR_saveToPersistentStoreAndWait()

    }
    
    private func addinitialstatetodefaultsession(session:CIDefaultSession){
        
        let stateentities = DefaultHealthSessionStateManager.sharedstateManager
        stateentities.name = session.name
        stateentities.started = "yes"
        stateentities.completed = "false"
        stateentities.identifier = session.identifier!
        stateentities.starttime = NSDate()
        stateentities.protocols = (NSUserDefaults.standardUserDefaults().objectForKey(session.identifier!) as? [[String:AnyObject]])!

    }
    
    func skipProtocol(identifier:String?) -> () {
        
        let context = NSManagedObjectContext.MR_defaultContext()
        if let calId = self.calendarEventOccurrenceId,
            let pId = self.protocolId,
            let localSession = CIHealthSessionManager.sharedManager.getSessionFromCalId(calId, protocolId:pId, inContext:context),
            let question = CIHealthSessionManager.sharedManager.getNextQuestionAfterSkipping(localSession, context:context,withidentifier:identifier!) {
            
            if question.identifier == identifier {
                nextProtocolElementId = nil
            }
            else
            {
                nextProtocolElementId = question.identifier
            }
            
        }
        else if let localSession = context.objectWithID(self.healthSessionPersistentId!) as? CIDefaultSession,
            let question = CIHealthSessionManager.sharedManager.getNextQuestionAfterSkippingDefaultSession(localSession, context:context,withidentifier:identifier!)
        {
            if question.identifier == identifier {
                nextProtocolElementId = nil
            }
            else
            {
                nextProtocolElementId = question.identifier
            }
        }
        else{
            
            CLSLogv("Inconsistent Data, no eleemnt found in skipToNextQuestion", getVaList([]))
           // CIHealthSessionPresenter.sharedPresenter.exitComplete()

        }

        
    }
    
    func progressToNextQuestion() {
        
        if let protocolElementId = nextProtocolElementId
        {
            self.protocolElementId = protocolElementId
            dispatch_async(dispatch_get_main_queue(), {
                
                // Ensure that entity passed to UI is on main thread context
                
                let mainContext = NSManagedObjectContext.MR_defaultContext()
                let session = mainContext.objectWithID(self.healthSessionPersistentId!) as? CIHealthSession
                let hsProtocol = session?.relatedProtocol
                let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                let question: CIProtocolElement = (elements?.filter{$0.identifier == protocolElementId}.first)!
                
                // TODO: Could be more generic...
                if question.element!.type == "Assessment" {
                    
                    self.handleAssesmentElement(question);
                    
                }
                else {
                    
                    CIHealthSessionPresenter.sharedPresenter.progressToQuestion(question)
                    
                }
                
            })
        }
        else {
            
            if let nextSession = CIHealthSessionManager.sharedManager.getNextSessionFromCalId(calendarEventOccurrenceId, context:NSManagedObjectContext.MR_defaultContext()) {
                
                if let question = CIHealthSessionManager.sharedManager.getNextQuestionInSession(nextSession, context:nil)
                {
                    
                    self.startSession(nextSession)
                    
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), {
                        CIHealthSessionPresenter.sharedPresenter.SessionFailure()
                    })
                    
                }
            }
                
            else {
                self.protocolElementId = nil
                
                dispatch_async(dispatch_get_main_queue(), {
                    CIHealthSessionPresenter.sharedPresenter.exitComplete()
                })
            }
        }
    }
    
    func next(value:AnyObject?) {
        
        
        var protocolElement : CIProtocolElement?
        var healthSessionElement : CIHealthSessionElement?
        var defaultSessionElement: CIDefaultSessionElement?
        
        MagicalRecord.saveWithBlock( {
            
            (context:NSManagedObjectContext!) -> Void in
            
            /*
             Check the defaultSession Element for the same and branch accordingly
             For a default session make a similar check and fetch the defaultsessionElement
             */
            
            branchcondition:
                if (self.CancelledMeasurement == "true"){
                if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
                {
                    
                    if let protocolElementId = self.protocolElementId, let _ = self.protocolId, let healthSessionId = self.healthSessionPersistentId {
                        
                        /*
                         Find protocol element
                         */
                        let session = context.objectWithID(healthSessionId) as? CIDefaultSession
                        let hsProtocol = session?.relatedProtocol
                        let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                        protocolElement = elements?.filter{$0.identifier == protocolElementId}.first
                        
                        if let protocolElement = protocolElement {
                            
                            defaultSessionElement = CIHealthSessionManager.sharedManager.getElementForQuestioninDefaultSession(protocolElement, session:session!, context:context)
                        }
                    }
                    
                    if let defaultSessionElement = defaultSessionElement, let protocolElement = protocolElement, let healthSessionId = self.healthSessionPersistentId  {
                        
                        _ = protocolElement.element!.type
                        let session = context.objectWithID(healthSessionId) as? CIDefaultSession
                        let hsProtocol = session?.relatedProtocol
                        
                        
                        CIHealthSessionManager.sharedManager.completeDefaultHealthSession(defaultSessionElement.ciDefaultSession, context:context, relatedProtocol:hsProtocol!)
                        
                    }
                }
                else{
                    
                    if let protocolElementId = self.protocolElementId, let _ = self.calendarEventOccurrenceId, let _ = self.protocolId, let healthSessionId = self.healthSessionPersistentId {
                        
                        /*
                         Find protocol element
                         */
                        let session = context.objectWithID(healthSessionId) as? CIHealthSession
                        let hsProtocol = session?.relatedProtocol
                        let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                        protocolElement = elements?.filter{$0.identifier == protocolElementId}.first
                        
                        if let protocolElement = protocolElement {
                            
                            healthSessionElement = CIHealthSessionManager.sharedManager.getElementForQuestion(protocolElement, session:session!, context:context)
                        }
                    }
                    
                    if let healthSessionElement = healthSessionElement, let _ = protocolElement {
                        CIHealthSessionManager.sharedManager.completeSession(healthSessionElement.ciSession, context:context)
                        
                    }
                    
                }
            }
            else if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
            {
                
                if let protocolElementId = self.protocolElementId, let _ = self.protocolId, let healthSessionId = self.healthSessionPersistentId {
                    
                    /*
                     Find protocol element
                     */
                    let session = context.objectWithID(healthSessionId) as? CIDefaultSession
                    let hsProtocol = session?.relatedProtocol
                    let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                    protocolElement = elements?.filter{$0.identifier == protocolElementId}.first
                    
                    if let protocolElement = protocolElement {
                        
                        defaultSessionElement = CIHealthSessionManager.sharedManager.getElementForQuestioninDefaultSession(protocolElement, session:session!, context:context)
                    }
                }
                
                if let defaultSessionElement = defaultSessionElement, let protocolElement = protocolElement, let healthSessionId = self.healthSessionPersistentId  {
                    
                    let protocolElementType = protocolElement.element!.type
                    
                    let session = context.objectWithID(healthSessionId) as? CIDefaultSession
                    let hsProtocol = session?.relatedProtocol
                    
                    
                    if protocolElementType == "TextMedia" {
                        
                        /*
                         Just submit the session element without any additional data
                         */
                        self.submitDefaultSessionElement(defaultSessionElement, inContext: context)
                    }
                    else if protocolElementType == "Measurement" {
                        
                        /*
                         In case of an measurement (aka "Vital"), we already submitted the value to the Session Manager, and we already know the next question. The nextProtocolElementId should already be set and the completeion block should lead self.progressToNextQuestion() properly to it
                         */
                        if self.nextProtocolElementId == nil {
                            
                            CIHealthSessionManager.sharedManager.completeDefaultHealthSession(defaultSessionElement.ciDefaultSession, context:context, relatedProtocol:hsProtocol!)
                        }
                    }
                    else if protocolElementType == "Assessment" {
                        
                        if self.nextProtocolElementId == nil {
                            
                            CIHealthSessionManager.sharedManager.completeDefaultHealthSession(defaultSessionElement.ciDefaultSession, context:context, relatedProtocol:hsProtocol!)
                        }
                        
                    }
                    else {
                        
                        if let answerSet = protocolElement.element!.answerSet {
                            
                            if answerSet.type == "Selection"{
                                
                                if let value = value as? CISelectionAnswerChoice {
                                    
                                    let localValue = context.objectWithID(value.objectID) as! CISelectionAnswerChoice
                                    
                                    self.submitSelectionBasedQuestionforDefaultSession(defaultSessionElement, value:localValue, context:context)
                                }
                                else if let values = value as? [CISelectionAnswerChoice]{
                                    
                                    self.submitemultiplechoiceAnswerforQuestion(defaultSessionElement, value:values , context:context)
                                    
                                }
                            }
                            else if answerSet.type == "Numeric"{
                                
                                self.submitRangeBasedQuestionforDefaultSession(defaultSessionElement, value:value, context:context)
                            }
                            else if answerSet.type == "Scale" {
                                
                                self.submitScaleBasedQuestionforDefaultSession(defaultSessionElement, value:value, context:context)
                                
                            }
                            else if answerSet.type == "OpenEnded" {//|| answerSet.type == "Numeric"{
                                
                                self.submitTextQuestionforDefaultSession(defaultSessionElement, value:value, context:context)
                            }
                        }
                    }
                }
                break branchcondition
            }//end of default condition
            else
            {
                if let protocolElementId = self.protocolElementId, let _ = self.calendarEventOccurrenceId, let _ = self.protocolId, let healthSessionId = self.healthSessionPersistentId {
                    
                    /*
                     Find protocol element
                     */
                    let session = context.objectWithID(healthSessionId) as? CIHealthSession
                    let hsProtocol = session?.relatedProtocol
                    let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                    protocolElement = elements?.filter{$0.identifier == protocolElementId}.first
                    
                    if let protocolElement = protocolElement {
                        
                        healthSessionElement = CIHealthSessionManager.sharedManager.getElementForQuestion(protocolElement, session:session!, context:context)
                    }
                }
                
                if let healthSessionElement = healthSessionElement, let protocolElement = protocolElement {
                    
                    let protocolElementType = protocolElement.element!.type
                    
                    if protocolElementType == "TextMedia" {
                        
                        /*
                         Just submit the session element without any additional data
                         */
                        self.submitHealthSessionElement(healthSessionElement, inContext: context)
                    }
                    else if protocolElementType == "Measurement" {
                        
                        /*
                         In case of an measurement (aka "Vital"), we already submitted the value to the Session Manager, and we already know the next question. The nextProtocolElementId should already be set and the completeion block should lead self.progressToNextQuestion() properly to it
                         */
                        if self.nextProtocolElementId == nil {
                            
                            CIHealthSessionManager.sharedManager.completeSession(healthSessionElement.ciSession, context:context)
                        }
                    }
                    else if protocolElementType == "Assessment" {
                        
                        if self.nextProtocolElementId == nil {
                            
                            CIHealthSessionManager.sharedManager.completeSession(healthSessionElement.ciSession, context:context)
                        }
                        
                    }
                    else {
                        
                        if let answerSet = protocolElement.element!.answerSet {
                            
                            if answerSet.type == "Selection" {
                                
                                if let value = value as? CISelectionAnswerChoice {
                                    
                                    let localValue = context.objectWithID(value.objectID) as! CISelectionAnswerChoice
                                    self.submitSelectionBasedQuestion(healthSessionElement, value:localValue, context:context)
                                }
                                else if let values = value as? [CISelectionAnswerChoice]{
                                    
                                    self.submitemultiplechoiceAnswerforQuestioninHealthSession(healthSessionElement, value:values , context:context)
                                    
                                }
                            }
                            else if answerSet.type == "Numeric"{
                                
                                self.submitRangeBasedQuestionforHealthSession(healthSessionElement, value:value, context:context)
                            }
                            else if answerSet.type == "Scale" {
                                
                                self.submitScaleBasedQuestionforHealthSession(healthSessionElement, value:value, context:context)
                                
                            }
                            else if (answerSet.type == "OpenEnded") {
                                
                                self.submitTextQuestion(healthSessionElement, value:value, context:context)
                            }
                            else
                            {
                                self.nextProtocolElementId = protocolElement.nextProtocolElementId
                            }
                        }
                    }
                }
                else {
                    
                    // Inconsistent data
                    // TODO: Display error
                    print("Inconsistent Data, no element found")
                    
                }
            }
            
            },
             completion: {
                
                (success, error) -> Void in
                                        
                                        if (self.CancelledMeasurement == "true"){
                                            
                                            if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
                                            {
                                                self.computenextStepsfordefaultSession()
                                            }
                                            else{
                                                self.computenextStepsforRegularHealthSession()
                                            }
                                        }
                                        else
                                        {
                                            
                                            if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
                                            {
                                                self.progressToNextQuestioninDefaultSession()
                                            }
                                            else{
                                                self.progressToNextQuestion()
                                            }
                                        }
            }
        )
    }
    
    private func computenextStepsfordefaultSession() -> () {
      
        self.protocolElementId = nil
        
        let mainContext = NSManagedObjectContext.MR_defaultContext()
        
        let defaultsessions = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]
        
        let sessionExecuted = defaultsessions!.filter{
            ($0.relatedProtocol?.identifier! == self.protocolId)
        }
        
        var nextSessionOrder = 0
        // Update the executed session
        for session in sessionExecuted{
            session.isExecuted = 1
            nextSessionOrder = session.protocolOrder!.intValue - 1
        }
        
        mainContext.MR_saveToPersistentStoreAndWait()
        
        if defaultsessions!.count == 1 {
            
            dispatch_async(dispatch_get_main_queue(), {
                
                let entity = DefaultHealthSessionStateManager.sharedstateManager
                entity.started = "false"
                entity.completed = "true"
                
                mainContext.MR_saveToPersistentStoreAndWait()
                
                CIHealthSessionPresenter.sharedPresenter.exitComplete()
                
            })
        }
        else
        {
            // filter the session based on unexecuted IDs
            let allsessionsDefault = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]
            
            let session = allsessionsDefault!.filter{($0.relatedProtocol != nil && $0.protocolOrder == nextSessionOrder)}
            
            if session.count > 0 {
                self.startdefaultSession(session.first!)
            }
                
            else
            {
                dispatch_async(dispatch_get_main_queue(), {
                    
                    let allsessions = CIDefaultSession.MR_findAllInContext(mainContext) as? [CIDefaultSession]
                    let executablesessions = allsessions!.filter{ $0.relatedProtocol != nil }
                    
                    for sessions in executablesessions{
                        sessions.isExecuted = 0
                    }
                    
                    let allStateEntities = DefaultHealthSessionStateManager.sharedstateManager
                    allStateEntities.started = "false"
                    allStateEntities.completed = "true"
                    mainContext.MR_saveToPersistentStoreAndWait()
                    CIHealthSessionPresenter.sharedPresenter.exitComplete()
                    
                })
                
            }
        }
    }
    
    private func computenextStepsforRegularHealthSession() -> () {
      
        if let nextSession = CIHealthSessionManager.sharedManager.getNextSessionFromCalId(self.calendarEventOccurrenceId, context:NSManagedObjectContext.MR_defaultContext()) {
            
            if let question = CIHealthSessionManager.sharedManager.getNextQuestionInSession(nextSession, context:nil)
            {
                
                self.startSession(nextSession)
                
            }
            else
            {
                dispatch_async(dispatch_get_main_queue(), {
                    CIHealthSessionPresenter.sharedPresenter.SessionFailure()
                })
                
            }
        }
            
        else {
            self.protocolElementId = nil
            
            dispatch_async(dispatch_get_main_queue(), {
                CIHealthSessionPresenter.sharedPresenter.exitComplete()
            })
        }
        
    }



    func submitTextQuestion(element:CIHealthSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        if let textValue = value as? String,
            let question = CIHealthSessionManager.sharedManager.setTextValueAndProgress(element, enteredValue:textValue, context:context) {
            
            self.nextProtocolElementId = question.identifier
        } else {
            self.nextProtocolElementId = nil
        }
    }

    func submitRangeBasedQuestion(element:CIHealthSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        if let selectedValue = value as? Int,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgress(element, selectedValue:selectedValue, context:context) {
            
            self.nextProtocolElementId = question.identifier
            
        } else {
            self.nextProtocolElementId = nil
        }
    }

    func submitSelectionBasedQuestion(element:CIHealthSessionElement, value:CISelectionAnswerChoice!, context:NSManagedObjectContext!) {
        
        if let question = CIHealthSessionManager.sharedManager.setSelectedAnswerAndProgress(element, selectedAnswer:value, context:context) {
            
            self.nextProtocolElementId = question.identifier
        } else {
            self.nextProtocolElementId = nil
        }
    }
    
    func submitHealthSessionElement(healthSessionElement: CIHealthSessionElement, inContext context: NSManagedObjectContext) {
        
        let sessionManager = CIHealthSessionManager.sharedManager
        if let nextElement = sessionManager.progressWithHealthSessionElement(healthSessionElement, inContext: context) {
            
            nextProtocolElementId = nextElement.identifier
        }
        else {
            nextProtocolElementId = nil
        }
    }
    
    func submitAssessmentMediaQuestion(element:CIHealthSessionElement, context:NSManagedObjectContext!) {
        
        if let question = CIHealthSessionManager.sharedManager.setAssessmentMediaAndProgress(element, context:context) {
            
            self.nextProtocolElementId = question.identifier
            
        } else {
            
            self.nextProtocolElementId = nil
            
        }
    }
    
    
    func submitRangeBasedQuestionforHealthSession(element:CIHealthSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        
        if  let selectedValue = value as? Int,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgressforHealthSession(element, selectedValue:selectedValue, context:context) {
            
            self.nextProtocolElementId = question.identifier
            
        }
        else if let selectedValue = value as? AnyObject?,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgressforNumericQuestionInHealthSession(element, selectedValue:selectedValue!, context:context)
        {
            self.nextProtocolElementId = question.identifier
        }
        else {
            self.nextProtocolElementId = nil
        }
    }
    
    
    func submitScaleBasedQuestionforHealthSession(element:CIHealthSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        
        if let selectedValue = value as? AnyObject?,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgressforScaleQuestionInHealthSession(element, selectedValue:selectedValue!, context:context)
        {
            self.nextProtocolElementId = question.identifier
        }
        else {
            self.nextProtocolElementId = nil
        }
    }
    

    
    /*
     Branching flow for a default session
     */
    
    func submitTextQuestionforDefaultSession(element:CIDefaultSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        
        if let textValue = value as? String,
            let question = CIHealthSessionManager.sharedManager.setTextValueAndProgressDefaultSession(element, enteredValue:textValue, context:context) {
            
            self.nextProtocolElementId = question.identifier
        } else {
            self.nextProtocolElementId = nil
        }
    }
    
    func submitRangeBasedQuestionforDefaultSession(element:CIDefaultSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        
        if  let selectedValue = value as? Int,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgressforDefaultSession(element, selectedValue:selectedValue, context:context) {
            
            self.nextProtocolElementId = question.identifier
            
        }
        else if let selectedValue = value as? AnyObject?,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgressforNumericQuestionInDefaultSession(element, selectedValue:selectedValue!, context:context)
        {
             self.nextProtocolElementId = question.identifier
        }
        else {
            self.nextProtocolElementId = nil
        }
    }
    
    
    func submitScaleBasedQuestionforDefaultSession
        (element:CIDefaultSessionElement, value:AnyObject?, context: NSManagedObjectContext!) {
        
        if let selectedValue = value as? AnyObject?,
            let question = CIHealthSessionManager.sharedManager.setRangeValueAndProgressforScaleQuestionInDefaultSession(element, selectedValue:selectedValue!, context:context)
        {
            self.nextProtocolElementId = question.identifier
        }
        else {
            self.nextProtocolElementId = nil
        }
    }

    
    func submitSelectionBasedQuestionforDefaultSession(element:CIDefaultSessionElement, value:CISelectionAnswerChoice!, context:NSManagedObjectContext!) {
        
        if let question = CIHealthSessionManager.sharedManager.setSelectedAnswerAndProgressforDefaultSession(element, selectedAnswer:value, context:context) {
            
            self.nextProtocolElementId = question.identifier
        } else {
            self.nextProtocolElementId = nil
        }
    }
    
    func submitemultiplechoiceAnswerforQuestion(element:CIDefaultSessionElement, value:[CISelectionAnswerChoice], context:NSManagedObjectContext!) {
        
        if let question = CIHealthSessionManager.sharedManager.setSelectedAnswerAndProgressforDefaultSessionMultiselectQuestions(element, selectedAnswers:value, context:context) {
            
            self.nextProtocolElementId = question.identifier
        } else {
            self.nextProtocolElementId = nil
        }
    }
    
    func submitemultiplechoiceAnswerforQuestioninHealthSession(element:CIHealthSessionElement, value:[CISelectionAnswerChoice], context:NSManagedObjectContext!){
        
        if let question = CIHealthSessionManager.sharedManager.setSelectedAnswerAndProgressforHealthSessionMultiselectQuestions(element, selectedAnswers:value, context:context) {
            
            self.nextProtocolElementId = question.identifier
        } else {
            self.nextProtocolElementId = nil
        }

    }
    
    func submitDefaultSessionElement(healthSessionElement: CIDefaultSessionElement, inContext context: NSManagedObjectContext) {
        
        let sessionManager = CIHealthSessionManager.sharedManager
        if let nextElement = sessionManager.progressWithDefaultSessionElement(healthSessionElement, inContext: context) {
            
            nextProtocolElementId = nextElement.identifier
        }
        else {
            nextProtocolElementId = nil
        }
    }
    
    func submitAssessmentMediaQuestionforDefaultSession(element:CIDefaultSessionElement, context:NSManagedObjectContext!) {
        
        if let question = CIHealthSessionManager.sharedManager.setAssessmentMediaAndProgressForDefaultSession(element, context:context) {
            
            self.nextProtocolElementId = question.identifier
            
        } else {
            
            self.nextProtocolElementId = nil
            
        }
    }
    
}

//MARK:- Measurements Flows initialization

extension CIHealthSessionInteractor {
    
    func progressToAssesmentElement(element: CIProtocolElement){
        
        CIHealthSessionPresenter.sharedPresenter.progressToStethescope(element)
    
    }
    
    func progressToMeasurementElement(element: CIProtocolElement, withCollectType forcedCollectType: CIVitalOptionsType?) {
        
        assert(element.element!.type == "Measurement")
        
        var result = true
        
        
        if element.element!.measurementType != nil {
            
            /*
             Determine what are possible ways of taking the measurement
             */
            let measurementType = CIMeasurementType(rawValue: element.element!.measurementType!.intValue)
            var measurementCollectType: CIVitalOptionsType!
            
            if let forcedCollectType = forcedCollectType {
                measurementCollectType = forcedCollectType
            }
            else {
                measurementCollectType = CISettings.getVitalOptions(measurementType)
            }
            
            /*
             Check for existing measurement to use and skip displaying the question.
             */
            let vitalsInteractor = VitalsInteractor();
            if let measurement = vitalsInteractor.getAcceptableExistingMeasurement(measurementType) {
                
                MagicalRecord.saveWithBlock({
                    (context:NSManagedObjectContext!) -> Void in
                    
                    /*
                     Carefully get prerequisite data and find next question from un[re]submitted measurement.
                     */
                    if let calId = self.calendarEventOccurrenceId,
                        let pId = self.protocolId,
                        let protocolElementId = self.protocolElementId,
                        
                        let session = CIHealthSessionManager.sharedManager.getSessionFromCalId(calId, protocolId:pId, inContext:context) {
                        
                        /*
                         Find protocol element
                         */
                        let hsProtocol = session.relatedProtocol
                        let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                        let question = elements?.filter{$0.identifier == protocolElementId}.first
                        if let question = question {
                            
                            let element = CIHealthSessionManager.sharedManager.getElementForQuestion(question, session:session, context:context)
                            
                            if let element = element {
                                
                                // Get the next questiojn, which might be nil if we're at the end of the protocol
                                let nextQuestion = CIHealthSessionManager.sharedManager.useExistingMeasurement(measurement, sessionElement:element, context:context)
                                self.nextProtocolElementId = nextQuestion?.identifier
                            }
                        }
                    }
                    
                    }, completion: { (success, error) -> Void in
                        self.next(nil)
                })
            }
                /*
                 We need to aquire a new measurement
                 */
            else {
                
                /*
                 Choose the flow
                 */
                if measurementCollectType == CIVitalOptionsManual {
                    
                    /*
                     Manual only. Show the Manual Measurement screen
                     */
                    CIHealthSessionPresenter.sharedPresenter.showManualInputScreenWithMeasurementType(measurementType)
                }
                else if measurementCollectType == CIVitalOptionsWireless {
                    
                    /*
                     Wireless only - check for the kind of measurement
                     */
                    if measurementType == CIMeasurementTypePeakFlow {
                        
                        /*
                         We don't have an external app for peak flow measurements - a special screen is used
                         */
                        CIHealthSessionPresenter.sharedPresenter.showWirelessPeakFlowScreen()
                    }

                    else if measurementType == CIMeasurementTypeWeight{
                        
                        //CIHealthSessionPresenter.sharedPresenter.showscreenwithAnDWS()
                        
                        if(NSUserDefaults.standardUserDefaults().valueForKey("Weight Scale") as! String == "AnD"){
                            CIHealthSessionPresenter.sharedPresenter.showscreenwithAnDWS()}
                        else{
                            /*
                             Go to external app
                             */
                            result = CIAppDelegate.sharedDelegate().tryLaunchMeasurementAppWithType(measurementType)
                            
                            if result {
                                
                                CISettings.setHSExternalMeasurement(true)
                            }
                        }

                    }

                    else if measurementType == CIMeasurementTypeBloodPressure{
                        
                        //CIHealthSessionPresenter.sharedPresenter.showscreenwithAnDBP()
                        
                        if(NSUserDefaults.standardUserDefaults().valueForKey("BP Cuff")  as! String == "AnD"){
                            CIHealthSessionPresenter.sharedPresenter.showscreenwithAnDBP()}
                        else{
                            /*
                             Go to external app
                             */
                            result = CIAppDelegate.sharedDelegate().tryLaunchMeasurementAppWithType(measurementType)
                            
                            if result {
                                
                                CISettings.setHSExternalMeasurement(true)
                            }
                        }
                    }
                    else if measurementType == CIMeasurementTypeOxygen{
                    
                        if (NSUserDefaults.standardUserDefaults().valueForKey("Pulse Oximeter")  as! String == "Nonin")
                        {
                            CIHealthSessionPresenter.sharedPresenter.showscreenwithNoninPulseOx()
                        }
                        else {
                            
                            /*
                             Go to external app
                             */
                            result = CIAppDelegate.sharedDelegate().tryLaunchMeasurementAppWithType(measurementType)
                            
                            if result {
                                
                                CISettings.setHSExternalMeasurement(true)
                            }
                        }
                    }

                    else {
                        
                        /*
                         Go to external app
                         */
                        result = CIAppDelegate.sharedDelegate().tryLaunchMeasurementAppWithType(measurementType)
                        
                        if result {
                            
                            CISettings.setHSExternalMeasurement(true)
                        }
                    }
                }
                else {
                    
                    /*
                     Not determined, so can be either manual or wireless. Show the Choice screen
                     */
                    //check if it is a default session.IF it is launch the default session
                    let session = CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState()//defaults.valueForKey("com.careinnovations.defaultsesssionstarted") as? String
                    
                    if session == true{
                        let sessionName = CIHealthSessionInteractor.sharedInteractor.returndefaultsessionname()//defaults.valueForKey("com.careinnovations.defaultsessionname") as? String
                        CIHealthSessionPresenter.sharedPresenter.showChoiceScreen(sessionName)
                    }
                    else{
                        let calendarItem = CIHealthSessionManager.sharedManager.calendarItemForId(calendarEventOccurrenceId!)
                        CIHealthSessionPresenter.sharedPresenter.showChoiceScreen(calendarItem?.name)
                    }
                }
                
                if result {
                    
                    protocolElementId = element.identifier
                }
                else {
                    
                    /*
                     This means that it's impossible to open iHealth app (because it isn't installed)
                     */
                    submitSessionMeasurement(nil, withNilNext:false)
                }
            }
        }
        else {
            /*
             This means that we've hit an unsupported measurement type.
             For now we just advance and ignore instead of crashing
             */
            submitSessionMeasurement(nil, withNilNext:true)
        }
    }
}

//MARK:- Measurement Flows finalization

//MARK:- Other
extension CIHealthSessionInteractor : StethRecordViewControllerDelegate {
    
    func dismissViewController(viewController :UIViewController) {
        
        viewController.dismissViewControllerAnimated(true) { () -> Void in
            
            self.progressToNextQuestion()
            
        }
    }
    
    func stethRecordViewController(viewController: StethRecordViewController, finishedRecordingAtPath path:String, forProtocolElementID:String, fileName: String) {
        
        let vitalsInteractor = VitalsInteractor()
        
        // Save file and media object, then move on
        MagicalRecord.saveWithBlock({
            (context:NSManagedObjectContext!) -> Void in
            
            self.nextProtocolElementId = nil
            
            if let calId = self.calendarEventOccurrenceId,
                let pId = self.protocolId,
                let session = CIHealthSessionManager.sharedManager.getSessionFromCalId(calId, protocolId:pId, inContext:context) {
                
                //				let question = CIProtocolElement.MR_findFirstByAttribute("identifier", withValue:forProtocolElementID, inContext:context)
                
                /*
                 Find protocol element
                 */
                let hsProtocol = session.relatedProtocol
                let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                let question = elements?.filter{$0.identifier == forProtocolElementID}.first
                if let question = question {
                    
                    if let element = CIHealthSessionManager.sharedManager.getElementForQuestion(question, session:session, context:context) {
                        
                        vitalsInteractor.saveAssessmentMedia(path, element:element, protocolElementId:forProtocolElementID, fileName:fileName, contentType:"audio/mp3", mediaType:"Audio", context:context,
                            complete: {
                                (media, success:Bool, error:NSError?) -> Void in
                                
                                self.submitAssessmentMediaQuestion(element, context:context)
                        })
                    }
                }
            }
            }, completion: { (success, error) -> Void in
                self.next(nil)
        })
    }
}

extension CIHealthSessionInteractor {
    
    
    func submitSessionMeasurement(measurement:CIMeasurement?, withNilNext:Bool) {
        
        MagicalRecord.saveWithBlock({
            (context:NSManagedObjectContext!) -> Void in
            
            // nil nextProtocolElementId will send use out of the protocol
            self.nextProtocolElementId = nil
            /*
             For a default Session
             */
            if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
            {
                
                if let protocolElementId = self.protocolElementId,
                    let pid = self.protocolId,
                    let session = CIHealthSessionManager.sharedManager.getDefaultSessionforSavingwithProtocol(WithPid: pid,inContext: context)
                {
                    /*
                     Find protocol element
                     */
                    let hsProtocol = session.relatedProtocol//session.protocols![0] as? CIDefaultSessionProtocol
                    let elements = hsProtocol?.protocolElements.array as? [CIProtocolElement]
                    let question: CIProtocolElement = (elements?.filter{$0.identifier == protocolElementId}.first)!
                    
                    
                    if let element = CIHealthSessionManager.sharedManager.getElementForQuestioninDefaultSessionMeasurement(question, session:session, context:context) {
                        
                        if measurement == nil {
                            // Canceled quesiton
                            if let ciProtocol = session.relatedProtocol,//session.protocols![0] as? CIDefaultSessionProtocol,
                                let nextQuestion = ciProtocol.nextDefaultQuestion(element.protocolElementId) {
                                self.nextProtocolElementId = nextQuestion.identifier
                            }
                        } else if let nextQuestion = CIHealthSessionManager.sharedManager.setMeasurementforDefaultSession(measurement, sessionElement:element, context:context) {
                            
                            self.nextProtocolElementId = nextQuestion.identifier
                        }
                    }
                }
                
            }
            /*
            For a regular health session
            */
            else if let protocolElementId = self.protocolElementId,
                let calId = self.calendarEventOccurrenceId,
                let pId = self.protocolId,
                let session = CIHealthSessionManager.sharedManager.getSessionFromCalId(calId, protocolId:pId, inContext:context) {
                
                //let question = CIProtocolElement.MR_findFirstByAttribute("identifier", withValue: protocolElementId, inContext:context)
                /*
                 Find protocol element
                 */
                let hsProtocol = session.relatedProtocol
                let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
                let question = elements?.filter{$0.identifier == protocolElementId}.first
                
                if let question = question {
                    
                    if let element = CIHealthSessionManager.sharedManager.getElementForQuestion(question, session:session, context:context) {
                        
                        if measurement == nil { // Canceled quesiton
                            if let ciProtocol = session.relatedProtocol,
                                let nextQuestion = ciProtocol.nextDefaultQuestion(element.protocolElementId) {
                                
                                self.nextProtocolElementId = nextQuestion.identifier
                                
                            }
                        } else if let nextQuestion = CIHealthSessionManager.sharedManager.setMeasurement(measurement, sessionElement:element, context:context) {
                            
                            self.nextProtocolElementId = nextQuestion.identifier
                        }
                    }
                }
            }
            }, completion: { (success, error) -> Void in
                if withNilNext {
                    self.next(nil)
               }
        })
    }
    
    
}

extension CIHealthSessionInteractor{

    func FetchDefaultSessionState() -> Bool {
        
        let defaultsessionstate = DefaultHealthSessionStateManager.sharedstateManager
        let state = defaultsessionstate.started
        if state == nil || state == "" || state == "false"{
            return false
        }else{
            return true
        }

    }
    
    func returndefaultsessionname() -> String! {
        
        let defaultsessionstate = DefaultHealthSessionStateManager.sharedstateManager
        let state = defaultsessionstate
        if state.started != nil{
            if state.started == "yes" {
                return state.name
            }
        }
        return ""
    }
}

// Mark
extension CIHealthSessionInteractor {
    
    func getCurrentQuestion() -> CIProtocolElement? {
        
        var question: CIProtocolElement?
        /*
         Find protocol element
         */
        
        if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true{
            let mainContext = NSManagedObjectContext.MR_defaultContext()
            let session = mainContext.objectWithID(self.healthSessionPersistentId!) as? CIDefaultSession
            let hsProtocol = session?.relatedProtocol
            let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
            question = elements?.filter{$0.identifier == protocolElementId}.first

        }
        else  if let elementId = protocolElementId, let sessionId = healthSessionPersistentId {
            let mainContext = NSManagedObjectContext.MR_defaultContext()
            let session = mainContext.objectWithID(sessionId) as? CIHealthSession
            let hsProtocol = session?.relatedProtocol
            let elements = hsProtocol?.protocolElements?.array as? [CIProtocolElement]
            question = elements?.filter{$0.identifier == elementId}.first
        }

        return question
    }
    
    func mediaTypeForAPIName(mediaTypeAPIName: String) -> HealthSessionTextMediaViewController.MediaType? {
        
        var type: HealthSessionTextMediaViewController.MediaType?
        
        switch(mediaTypeAPIName) {
            
        case "Image":
            type = .Image
        case "Video":
            type = .Video
        default:
            break
        }
        
        return type
    }
}

