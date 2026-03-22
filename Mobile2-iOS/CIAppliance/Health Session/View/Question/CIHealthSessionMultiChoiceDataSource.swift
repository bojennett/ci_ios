//
//  CIHealthSessionMultiChoiceDataSource.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 1/30/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class CIHealthSessionMultiChoiceDataManager:NSObject{

    static let sharedDataManager: CIHealthSessionMultiChoiceDataManager = {
        let sharedDataManager = CIHealthSessionMultiChoiceDataManager()
        return sharedDataManager
    }()

    var selectionTracker:NSMutableArray = []
    var selectionAnswerChoices:[CISelectionAnswerChoice] = []
    var selectionAnswers:[CISelectionAnswerChoice] = []
    
    func returntotalchoices(answerChoices:CIProtocolElement) -> Int {
        
        let protocolElement = answerChoices
        let options = protocolElement.element?.answerSet?.selectionAnswerChoices
        return options!.count
    }
    
    func Choiceanswers(answerChoices:CIProtocolElement) -> [String] {
        var ChoicesArray = [String]()
        let protocolElement = answerChoices
        let options = protocolElement.element?.answerSet?.selectionAnswerChoices

        for multichoiceOption in options! {
            let multichoiceOption = multichoiceOption as? CISelectionAnswerChoice
            ChoicesArray.append(multichoiceOption!.answerString.text!)
        }
        return ChoicesArray
    }
    
    func returnQuestionText(question:CIProtocolElement) -> String {
        let element = question.element
        return (element?.questionElementString.text)!
    }
    
    func TrackSelection(passedValue value:String) ->() {
        selectionTracker.addObject(value)
      
        for obj in selectionAnswers {
            let obj = obj as! CISelectionAnswerChoice
            if obj.answerString.text == value {
                selectionAnswerChoices.append(obj)
            }
        }
    }
    
    func checkDuplicate(passedValue value:String) -> Bool {
       
        if selectionTracker.containsObject(value){
            selectionTracker.removeObject(value)
            return true
        }
        
        return false
    }
    
    func multiselectAnswers() -> Int {
        return selectionTracker.count
    }
    
    func proceedWithhealthSession(answerChoices:CIProtocolElement) -> AnyObject? {
        
        let protocolElement = answerChoices
        let options = protocolElement.element?.answerSet?.selectionAnswerChoices
    
        selectionAnswerChoices.removeAll()
        
        for multichoiceOption in options! {
            let multichoiceOption = multichoiceOption as? CISelectionAnswerChoice
            if selectionTracker.containsObject(multichoiceOption!.answerString.text!) {
                selectionAnswerChoices.append(multichoiceOption!)
            }
        }
        selectionTracker.removeAllObjects()

        return selectionAnswerChoices
    }
    
}