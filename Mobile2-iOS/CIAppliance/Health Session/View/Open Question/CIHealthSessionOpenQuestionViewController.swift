//
//  CIHealthSessionOpenQuestionViewController.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/20/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CIHealthSessionOpenQuestionViewController: CIHealthSessionBaseViewController, UITextViewDelegate {

	@IBOutlet weak var questionText: UILabel!
	@IBOutlet weak var nextButton : CIButton!
	@IBOutlet weak var content : UIView!
	@IBOutlet weak var scroll : UIScrollView!
	
	@IBOutlet weak var openText : UITextView!
	
    override func viewDidLoad() {
		
        super.viewDidLoad()
		 nextButton.setTitle(NSLocalizedString("Next Step", comment: ""), forState: UIControlState.Normal)
		nextButton?.enabled = false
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

		openText.layer.cornerRadius = 15.0
		openText.layer.borderWidth = 1.0
		openText.layer.borderColor = UIColor.lightGrayColor().CGColor
		
		questionText!.text = question.element!.questionElementString.text
	}

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
	
	@IBAction func nextButtonTapped(sender:UIButton!) {
		if hasText(openText) {
			interactor!.next(openText.text)
		}
	}
	
	
	
	func keyboardWillAppear(notification: NSNotification) {
		let userInfo = notification.userInfo!
		let keyboardFrame:CGRect = (userInfo[UIKeyboardFrameBeginUserInfoKey] as! NSValue).CGRectValue()
		//keyboardFrame = self.view.convertRect(keyboardFrame, fromView: nil)
		
		var contentInset:UIEdgeInsets = scroll.contentInset
		contentInset.bottom = keyboardFrame.size.height
		scroll.contentInset = contentInset
		let point = CGPoint(x:scroll.frame.origin.x, y:scroll.frame.origin.y)
		scroll.setContentOffset(point, animated:true)
		scroll.scrollRectToVisible(openText.frame, animated: true)
	}
	
	func keyboardWillHide(notification: NSNotification) {
		scroll.contentInset = UIEdgeInsetsZero
	}
	
	private func hasText(textView: UITextView) -> Bool {
		if let text = openText.text {
			return text.lengthOfBytesUsingEncoding(NSUTF8StringEncoding) > 0
		}
		
		return false
	}

	func textViewDidChange(textView: UITextView) {
		self.nextButton?.enabled = hasText(textView)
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

extension CIHealthSessionOpenQuestionViewController {
	
	override func decodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.decodeRestorableStateWithCoder(coder)
		
		/*
		Both presenter and interactor are restored at this moment
		*/
		refreshUI()
	}
}
