//
//  CIHealthSessionScaleQuestionViewController.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 1/20/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CIHealthSessionScaleQuestionViewController: CIHealthSessionBaseViewController {
    
    @IBAction func ModifiedScale(sender: UISlider) {
        sliderValue = sender.value
        
    }
   
    @IBOutlet weak var questionText: UILabel!
    @IBOutlet weak var nextButton: CIButton!
    @IBOutlet weak var content: UIView!
    @IBOutlet weak var valueSlider: ASValueTrackingSlider!
    
    dynamic var sliderValue:Float = 0.0
    let step:Float = 1.0
     private var kvoContext: UInt8 = 1
    
    @IBAction func DecrementScale(sender: AnyObject){
        if !(sliderValue == valueSlider.minimumValue ){
            sliderValue = sliderValue - step
        }
        valueSlider.setValue(sliderValue,animated:true)
        selection = Int(sliderValue)
        nextButton?.enabled = true
    }
    
    
    @IBAction func IncrementScale(sender: AnyObject){
        if !(sliderValue == valueSlider.maximumValue) {
            sliderValue = sliderValue + step
        }
       valueSlider.setValue(sliderValue, animated: true)
        selection = Int(sliderValue)
       nextButton?.enabled = true
    }
    
    @IBOutlet weak var MinLabel: UILabel!
    @IBOutlet weak var LabelMax: UILabel!
    let BUTTON_GAP = 10
    let BOTTON_WIDTH = 215
    let MAX_BUTTONS = 10
    
    var answerButtons : NSMutableArray = []
    var orderedAnswers : NSMutableArray = []
    var selection : AnyObject?
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        refreshUI()
    }
    
    private func refreshUI() {
        
        guard isViewLoaded() else {
            return
        }
        
        guard let question = interactor?.getCurrentQuestion() else {
            return
        }
        
        buildView(question)
    }
    
    private func buildView(question:CIProtocolElement) {
        let element = question.element
        
        if element!.answerSet != nil {
            decorateScaleQuestion(question)
            valueSlider.addTarget(self, action:"sliderValueChanged:", forControlEvents: UIControlEvents.ValueChanged)

            return
        }

        // Decorate differntly based on question type
        self.valueSlider.maximumValue = 255.0
        self.valueSlider.popUpViewCornerRadius = 0.0
        self.valueSlider.popUpViewColor = UIColor.init(hue: 0.55, saturation: 0.8, brightness: 0.51, alpha: 1)
        self.valueSlider.font = UIFont.init(name: "GillSans-Bold", size: 22)
        self.valueSlider.textColor = UIColor.init(hue: 0.55, saturation: 1.0, brightness: 0.5, alpha: 1)
        self.valueSlider.popUpViewWidthPaddingFactor = 1.7;

        // TODO: Temp workaround to help show where you are for unimplemented question types.
        if let text = element!.text {
            questionText.text = text.text
        } else if element!.answerSet != nil {
            questionText.text = element!.answerSet!.name
        }
    
    }
    
    func sliderValueChanged(sender: AnyObject) {
        self.nextButton.enabled = true
        sliderValue = valueSlider.value
        selection = Int(sliderValue)
     //   interactor?.next(selection)
    }
    
    func decorateScaleQuestion(question:CIProtocolElement) {
        
        questionText!.text = question.element!.questionElementString.text
        
        let lowValue : Float = question.element!.answerSet!.lowValue!.floatValue
        let highValue : Float = question.element!.answerSet!.highValue!.floatValue

        valueSlider.minimumValue = lowValue
        valueSlider.maximumValue = highValue
        
        MinLabel.text = question.element!.answerSet!.lowValue!.stringValue
        LabelMax.text = question.element!.answerSet!.highValue!.stringValue
        
        sliderValue = lowValue

    }
    
    func makeQuestionButton(frame : CGRect, text : String) -> CIButton {
        
        let button = CIButton(frame : frame)
        
        button.setTitleColor(UIColor(red:1, green:1, blue:1, alpha:0.5), forState:UIControlState.Highlighted)
        button.buttonStyle = CIButtonStyleGray
        button.setTitle(text, forState:UIControlState.Normal)
        button.addTarget(self, action:#selector(answerButtonTapped(_:)), forControlEvents:UIControlEvents.TouchUpInside)
        button.titleLabel!.font = UIFont.boldSystemFontOfSize(30)
        button.titleLabel!.adjustsFontSizeToFitWidth = true
        
        return button
    }
    
    @IBAction func answerButtonTapped(sender:UIButton!) {
        
        let index = answerButtons.indexOfObject(sender)
        
        for item in answerButtons {
            let button = item as? CIButton
            button!.selected = button == sender
        }
        
        if answerButtons.count >= index {
            selection = orderedAnswers.objectAtIndex(index)
        }
        
        self.nextButton.enabled = true
    }
    
    @IBAction func nextButtonTapped(sender:UIButton!) {
        interactor!.next(selection)
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
     // Get the new view controller using segue.destinationViewController.
     // Pass the selected object to the new view controller.
     }
     */
    
}

//MARK:- State Restoration

extension CIHealthSessionScaleQuestionViewController {
    
    override func decodeRestorableStateWithCoder(coder: NSCoder) {
        
        super.decodeRestorableStateWithCoder(coder)
        
        /*
         Both presenter and interactor are restored at this moment
         */
        refreshUI()
    }
}
