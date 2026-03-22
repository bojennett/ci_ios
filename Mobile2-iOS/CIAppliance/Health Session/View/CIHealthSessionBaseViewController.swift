//
//  CIHealthSessionBaseViewController.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/1/16.
//	Copyright © 2016 Productive Edge. All rights reserved.
//

import Foundation

class CIHealthSessionBaseViewController : UIViewController, CIMainHeaderViewDelegate, CIHealthSessionElementViewController {
	
	var presenter : CIHealthSessionPresenter?
	var interactor : CIHealthSessionInteractor?
    //TODO: change this - View layer (including any View Controllers) MUST NOT know anything about Interactor layer
	
	var calendarName: String? {
		
		didSet {
			refreshHeader()
		}
	}
	
	@IBOutlet weak var header: CIMainHeaderView!
}

//MARK:- State Restoration

extension CIHealthSessionBaseViewController {
	
	override func encodeRestorableStateWithCoder(coder: NSCoder) {

		super.encodeRestorableStateWithCoder(coder)

		coder.encodeObject(calendarName, forKey: "calendarName")
	}
	
	override func decodeRestorableStateWithCoder(coder: NSCoder) {

		super.decodeRestorableStateWithCoder(coder)
		
		calendarName = coder.decodeObjectForKey("calendarName") as? String
		
		presenter = CIHealthSessionPresenter.sharedPresenter
		interactor = CIHealthSessionInteractor.sharedInteractor
	}
}

//MARK:- UI

extension CIHealthSessionBaseViewController {
	
	override func viewDidLoad() {

		super.viewDidLoad()
		
		header.delegate = self
		refreshHeader()
	}
	
	private func refreshHeader() {
		
		guard isViewLoaded() else {
			return
		}
		
		header.title = calendarName
	}
}

//MARK:- Busy indicator

extension CIHealthSessionBaseViewController {
	
	func showSpinnerInView(view : UIView) -> UIActivityIndicatorView {
		let spinner = UIActivityIndicatorView(activityIndicatorStyle : UIActivityIndicatorViewStyle.Gray)
		var frame = spinner.frame
		frame.origin.x = view.frame.size.width / 2 - frame.size.width / 2
		frame.origin.y = view.frame.size.height / 2 - frame.size.height / 2
		spinner.frame = frame
		view.addSubview(spinner)
		spinner.startAnimating()
		return spinner
	}
	
	func removeSpinner(spinner : UIActivityIndicatorView) {
		spinner.removeFromSuperview()
	}
}

//MARK:- CIMainHeaderViewDelegate

extension CIHealthSessionBaseViewController {
	
	func mainHeaderViewDidHomeButtonPressed() {
		// TODO: Generalize to generic logging
		//Flurry.logEvent("Health_Session_Incomplete", timed:YES)
		navigationController!.popToRootViewControllerAnimated(true)
	}
	
	func mainHeaderViewDidLogoTapped() {
		
	}
}
