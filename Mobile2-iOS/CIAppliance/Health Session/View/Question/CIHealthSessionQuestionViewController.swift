//
//  CIHealthSessionQuestionViewController.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/1/16.
//	Copyright © 2016 Productive Edge. All rights reserved.
//

import UIKit

@objc
class CIHealthSessionQuestionViewController : CIHealthSessionBaseViewController {

	@IBOutlet weak var questionText: UILabel!
	@IBOutlet weak var nextButton : CIButton!
	@IBOutlet weak var content : UIView!

	let BUTTON_GAP = 10
	let BOTTON_WIDTH = 215
	let MAX_BUTTONS = 10

	var answerButtons : NSMutableArray = []
	var orderedAnswers : NSMutableArray = []
	var selection : AnyObject?

    override func viewDidLoad() {
		
		super.viewDidLoad()
        nextButton.setTitle(NSLocalizedString("Next Step", comment: ""), forState: UIControlState.Normal)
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
        
        if let answerSet = element!.answerSet {
            if element!.type == "Question" && answerSet.type == "Selection" {
                decorateSelectionQuestion(question)
                return
            } else if element!.type == "Question" && answerSet.type == "Scale" {
                decorateScaleQuestion(question)
                return
            }
        }
        
        
		// Decorate differntly based on question type
		 
        // TODO: Temp workaround to help show where you are for unimplemented question types.
        if let text = element!.text {
            questionText.text = text.text
        } else if element!.answerSet != nil {
            questionText.text = element!.answerSet!.name
        }
        self.nextButton.enabled = true
		
    }
	
	func decorateSelectionQuestion(question:CIProtocolElement) {
        
        assert(question.element!.answerSet != nil, "Answer set is optional now (for assessment) but this method requires it's not nil")
		
		questionText!.text = question.element!.questionElementString.text
		
		let totalValueCount = question.element!.answerSet!.selectionAnswerChoices.count
		
		let left = 760
		let width = BOTTON_WIDTH
		var gap = 5
		let marginTopBottom = 20
		var height = Int((Int(self.content.frame.height) - (2 * marginTopBottom) - ((totalValueCount - 1) * gap)) / totalValueCount)
		
		if height > 120 {
			height = 120
			let margins = 2 * marginTopBottom
			let spaces = totalValueCount + 1
			let totalButtonHeight = totalValueCount * height
			gap = Int((Int(self.content.frame.height) - margins - totalButtonHeight) / spaces)
		}
		
		var buttonNum = 0

		answerButtons = NSMutableArray()
		orderedAnswers = NSMutableArray()
		
		if question.element!.answerSet!.selectionAnswerChoices.count > 0 {
			for item in question.element!.answerSet!.selectionAnswerChoices {
				let answer = item as! CISelectionAnswerChoice
				
				orderedAnswers.addObject(answer)
				
				let y = marginTopBottom + gap + Int(buttonNum * (gap + height))
				let buttonRect = CGRectMake(CGFloat(left), CGFloat(y), CGFloat(width), CGFloat(height))
				let button = self.makeQuestionButton(buttonRect, text:answer.answerString.text!)
				
				content.addSubview(button)
				answerButtons.addObject(button)
				
				buttonNum += 1
			}
		}
	}
	
	func decorateScaleQuestion(question:CIProtocolElement) {
        
        assert(question.element!.answerSet != nil, "Answer set is optional now (for assessment) but this method requires it's not nil")
        
		questionText!.text = question.element!.questionElementString.text
		
		let lowValue : Int = question.element!.answerSet!.lowValue!.integerValue
		var highValue : Int = question.element!.answerSet!.highValue!.integerValue

		var totalValueCount = highValue - lowValue + 1
		
		if totalValueCount > MAX_BUTTONS {
			highValue -= (totalValueCount - MAX_BUTTONS)
			totalValueCount = MAX_BUTTONS
		}

		let left = 760
		let width = BOTTON_WIDTH
		var gap = 5
		let marginTopBottom = 20
		var height = Int((Int(self.content.frame.height) - (2 * marginTopBottom) - (totalValueCount + 1)) / totalValueCount)
		
		if height > 120 {
			height = 120
			let margins = 2 * marginTopBottom
			let spaces = totalValueCount + 1
			let totalButtonHeight = totalValueCount * height
			gap = Int((Int(self.content.frame.height) - margins - totalButtonHeight) / spaces)
		}
		
		var buttonNum = 0
		
		answerButtons = NSMutableArray()
		orderedAnswers = NSMutableArray()
		
		for value in lowValue ... highValue {
			
			orderedAnswers.addObject(value)

			let y = marginTopBottom + gap + Int(buttonNum * (gap + height))
			let buttonRect = CGRectMake(CGFloat(left), CGFloat(y), CGFloat(width), CGFloat(height))
			let button = self.makeQuestionButton(buttonRect, text:String(value))
			
			content.addSubview(button)
			answerButtons.addObject(button)
			
			buttonNum += 1
		}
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

extension CIHealthSessionQuestionViewController {
	
	override func decodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.decodeRestorableStateWithCoder(coder)
		
		/*
		Both presenter and interactor are restored at this moment
		*/
		refreshUI()
	}
}
