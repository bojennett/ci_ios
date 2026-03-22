//
//  TimePopover.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


@objc protocol TimePopoverDelegate : NSObjectProtocol {

	func timePopoverDidPickTime(time: NSDate)
}


class TimePopover: NSObject {
	
	init(view: UIView, frame: CGRect, time: NSDate?, delegate: TimePopoverDelegate) {

		super.init()

		if let time = time {
			self.time = time
		}

		self.view = view
		self.frame = frame
		self.delegate = delegate
	}
	
    func show(datePickerMode :UIDatePickerMode) {
		
		/*
		Allows to set custom date and time for vital
		*/
		let popoverContent = UIViewController()
		
		let popoverView = UIView()
		popoverView.backgroundColor = UIColor.clearColor()
		
		let datePicker = UIDatePicker()
		datePicker.frame = CGRectMake(0,44,320, 216)
		datePicker.datePickerMode = datePickerMode
		datePicker.minuteInterval = 5
		datePicker.maximumDate = NSDate()
		datePicker.addTarget(self, action: #selector(dateDidPick(_:)), forControlEvents: UIControlEvents.ValueChanged)
		popoverView.addSubview(datePicker)
		
		popoverContent.view = popoverView
		popoverController = UIPopoverController(contentViewController: popoverContent)
		popoverController.delegate = self
		
		popoverController.setPopoverContentSize(CGSizeMake(320, 264), animated: false)
		popoverController.presentPopoverFromRect(frame, inView: view, permittedArrowDirections:UIPopoverArrowDirection.Up, animated: true)
	}
	
	private var time = NSDate()
	
	private var view: UIView!
	private var frame: CGRect!
	private weak var delegate: TimePopoverDelegate?
	
	private var popoverController: UIPopoverController!
}

extension TimePopover {
	
	func dateDidPick(sender: UIDatePicker) {
		
		time = sender.date
	}
}

extension TimePopover : UIPopoverControllerDelegate {
	
	func popoverControllerDidDismissPopover(popoverController: UIPopoverController) {

		delegate?.timePopoverDidPickTime(time)
	}
}
