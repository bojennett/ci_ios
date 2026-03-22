//
//  CINumericOpenQuestionViewController.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 1/19/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CINumericOpenQuestionViewController: CIHealthSessionBaseViewController, UITextViewDelegate,UITextFieldDelegate {
    
    @IBOutlet weak var errorAlertMsgLbl: UILabel!
    @IBOutlet weak var questionText: UILabel!
    @IBOutlet weak var minAndMaxLabel: UILabel!
    @IBOutlet weak var nextButton : CIButton!
    @IBOutlet weak var content : UIView!
    @IBOutlet weak var scroll : UIScrollView!
    @IBOutlet weak var unitLabel: UILabel!
    
    @IBOutlet weak var openTxtFld: UITextField!
    override func viewDidLoad() {
        
        super.viewDidLoad()
        errorAlertMsgLbl.textColor = UIColor.redColor()
        errorAlertMsgLbl.hidden = true
        nextButton?.enabled = false
        openTxtFld.keyboardType = UIKeyboardType.PhonePad
        openTxtFld.delegate = self
        refreshUI()
    }
    
    private func refreshUI() {
        
        guard isViewLoaded() else {
            return
        }
        
        guard let question = interactor?.getCurrentQuestion() else {
            return
        }
        
        decorateOpenQuestion(question)
    }
    
    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated)
        
        //keyboard observers
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(keyboardWillAppear(_:)), name: UIKeyboardWillShowNotification, object: nil)
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIKeyboardWillHideNotification, object: nil)
    }
    
    override func viewWillDisappear(animated: Bool) {
        super.viewWillDisappear(animated)
        NSNotificationCenter.defaultCenter().removeObserver(self)
    }
    
    func decorateOpenQuestion(question:CIProtocolElement) {
        
        self.openTxtFld.layer.cornerRadius = 15.0
        self.openTxtFld.layer.borderWidth = 1.0
        self.openTxtFld.layer.borderColor = UIColor.lightGrayColor().CGColor
        questionText!.text = question.element!.questionElementString.text
        
        self.setMaxAndMinValueForLabelDisplay()
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func nextButtonTapped(sender:UIButton!) {
        let CheckValidation = self.errorMsgDisplay()
        if CheckValidation == false
        {
            return
        }
        
        if hasText(self.openTxtFld) {
            interactor!.next(self.openTxtFld.text)
        }
    }
    
    
    
    func keyboardWillAppear(notification: NSNotification) {
        
    }
    
    func keyboardWillHide(notification: NSNotification) {
        scroll.contentInset = UIEdgeInsetsZero
    }
    
    private func hasText(textfield: UITextField) -> Bool {
        if let text = self.openTxtFld.text {
            return text.lengthOfBytesUsingEncoding(NSUTF8StringEncoding) > 0
        }
        
        return false
    }
    
    
    func textFieldDidChange(textfield:UITextField)
    {
        self.nextButton?.enabled = hasText(self.openTxtFld)
    }
    
    func textField(textField: UITextField, shouldChangeCharactersInRange range: NSRange, replacementString string: String) -> Bool {
        
        let text = (self.openTxtFld.text! as NSString).stringByReplacingCharactersInRange(range, withString: string)
        
        let formatter = NSNumberFormatter()
        
        let question = interactor?.getCurrentQuestion()
        let answerset = question!.element?.answerSet
        let unit = answerset?.decimalPlaces
        let minValueAllowed = answerset?.minValue.integerValue
        let maxValueAllowed = answerset?.maxValue.integerValue
        formatter.maximumFractionDigits = (unit?.integerValue)!
        formatter.maximum = maxValueAllowed
        
        
        if text == ""
        {
            nextButton?.enabled = false
            return true
            
        }
        
        if let hour = answerset?.decimalPlaces?.integerValue {
            switch hour {
            case 0:
                let characters = [Character](text.characters)
                for char in characters
                {
                    if char == "." {
                        return false
                    }
                }
                break
            case 1:
                
                let decimalPlacesLimit = 2
                let rangeDot = text.rangeOfString(".", options: .CaseInsensitiveSearch)
                
                if rangeDot?.count > 0
                {
                    if (text == ".")
                    {
                        print("textField already contains a separator")
                        return false
                    }
                    else {
                        
                        var explodedString = text.componentsSeparatedByString(".")
                        let decimalPart = explodedString[1]
                        if decimalPart.characters.count >= decimalPlacesLimit && !(text == "")
                        {
                            print("textField already contains \(decimalPlacesLimit) decimal places")
                            return false
                        }
                    }
                }
                
                break
            case 2:
                
                let decimalPlacesLimit = 3
                let rangeDot = text.rangeOfString(".", options: .CaseInsensitiveSearch)
                
                if rangeDot?.count > 0
                {
                    if (text == ".")
                    {
                        print("textField already contains a separator")
                        return false
                    }
                    else {
                        
                        var explodedString = text.componentsSeparatedByString(".")
                        let decimalPart = explodedString[1]
                        if decimalPart.characters.count >= decimalPlacesLimit && !(text == "")
                        {
                            print("textField already contains \(decimalPlacesLimit) decimal places")
                            return false
                        }
                    }
                }
                
                break
            case 3:
                
                let decimalPlacesLimit = 4
                let rangeDot = text.rangeOfString(".", options: .CaseInsensitiveSearch)
                
                if rangeDot?.count > 0
                {
                    if (text == ".")
                    {
                        print("textField already contains a separator")
                        return false
                    }
                    else {
                        
                        var explodedString = text.componentsSeparatedByString(".")
                        let decimalPart = explodedString[1]
                        if decimalPart.characters.count >= decimalPlacesLimit && !(text == "")
                        {
                            print("textField already contains \(decimalPlacesLimit) decimal places")
                            return false
                        }
                    }
                }
                
                break
            default:
                break
            }
        }
        
        
        if (formatter.numberFromString(text) != nil) {
            self.errorAlertMsgLbl.hidden = true
            nextButton?.enabled = true
            return true
        }
        else
        {
            self.errorAlertMsgLbl.hidden = true
            return true
        }
    }
    func errorMsgDisplay() -> Bool
    {
        let formatter = NSNumberFormatter()
        let question = interactor?.getCurrentQuestion()
        let answerset = question!.element?.answerSet
        let unit = answerset?.decimalPlaces
        let minValueAllowed = answerset?.minValue.integerValue
        let maxValueAllowed = answerset?.maxValue.integerValue
        
        formatter.maximumFractionDigits = (unit?.integerValue)!
        formatter.maximum = maxValueAllowed
        
        if (formatter.numberFromString(self.openTxtFld.text!))?.integerValue > maxValueAllowed || (formatter.numberFromString(self.openTxtFld.text!))?.integerValue < minValueAllowed
        {
            self.errorAlertMsgLbl.text = String(format: "Values in red must fall between [%d-%d]. Please check the numbers entered and try again.", minValueAllowed!, maxValueAllowed!)
            self.errorAlertMsgLbl.hidden = false
            return false
        }
        else
        {
            self.errorAlertMsgLbl.hidden = true
            return true
        }
        
    }
    
    func setMaxAndMinValueForLabelDisplay()
    {
        let question = interactor?.getCurrentQuestion()
        let answerset = question!.element?.answerSet
        print(answerset)
        
        let minValueAllowed = answerset?.minValue.integerValue
        let maxValueAllowed = answerset?.maxValue.integerValue
        
        let unit = answerset?.labelAfterValue?.text
        
        if let testDecimalPlace = answerset?.decimalPlaces?.integerValue {
            switch testDecimalPlace {
            case 0:
                self.minAndMaxLabel.text = "\(minValueAllowed!)(min) to \(maxValueAllowed!)(max)"
                 print(self.minAndMaxLabel.text)
                break
            case 1:
                self.minAndMaxLabel.text = String(format: "%.1f(min) to %.1f(max)", Float(minValueAllowed!),Float(maxValueAllowed!))
                print(self.minAndMaxLabel.text)
                break
            case 2:
                self.minAndMaxLabel.text = String(format: "%.2f(min) to %.2f(max)", Float(minValueAllowed!),Float(maxValueAllowed!))
                 print(self.minAndMaxLabel.text)
                break
            case 3:
                self.minAndMaxLabel.text = String(format: "%.3f(min) to %.3f(max)", Float(minValueAllowed!),Float(maxValueAllowed!))
                 print(self.minAndMaxLabel.text)
                break
            default:
                break
            }
        }
        self.unitLabel.text = unit
    }
    
}

//MARK:- State Restoration

extension CINumericOpenQuestionViewController {
    
    override func decodeRestorableStateWithCoder(coder: NSCoder) {
        
        super.decodeRestorableStateWithCoder(coder)
        
        /*
         Both presenter and interactor are restored at this moment
         */
        refreshUI()
    }
}

