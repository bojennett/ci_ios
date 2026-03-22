//
//  wvBaseViewController.swift
//  ios-sdk-test
//
//  Created by Joseph A. Bennett on 7/3/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import UIKit

class ciBaseViewController: UIViewController {
	
	var activityIndicator	: UIActivityIndicatorView!
	var activityMessage		: UILabel!

	override func viewDidLoad() {
		super.viewDidLoad()
		
		self.navigationController?.navigationBar.prefersLargeTitles	= true
		self.setNeedsStatusBarAppearanceUpdate()
		
		activityIndicator			= UIActivityIndicatorView(activityIndicatorStyle: .medium)
		activityIndicator.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)	// make bigger
		activityIndicator.color		= UIColor.darkGray
		view.addSubview(activityIndicator)
		
		activityMessage					= UILabel()
		activityMessage.backgroundColor	= .clear
		activityMessage.textColor		= UIColor.darkGray
		activityMessage.text			= ""
		activityMessage.font			= UIFont.systemFont(ofSize: 15.0)
		activityMessage.alpha			= 0.0
		view.addSubview(activityMessage)
		
		activityIndicator.translatesAutoresizingMaskIntoConstraints = false
		NSLayoutConstraint(item: activityIndicator, attribute: .centerX, relatedBy: .equal, toItem: view, attribute: .centerX, multiplier: 1, constant: 0).isActive = true
		NSLayoutConstraint(item: activityIndicator, attribute: .centerY, relatedBy: .equal, toItem: view, attribute: .centerY, multiplier: 1, constant: 0).isActive = true
		
		activityMessage.translatesAutoresizingMaskIntoConstraints = false
		NSLayoutConstraint(item: activityMessage, attribute: .centerX, relatedBy: .equal, toItem: view, attribute: .centerX, multiplier: 1, constant: 0).isActive = true
		NSLayoutConstraint(item: activityMessage, attribute: .top, relatedBy: .equal, toItem: activityIndicator, attribute: .bottom, multiplier: 1, constant: 12).isActive = true
	}
	
	//override var preferredStatusBarStyle: UIStatusBarStyle {
	//	return Themes.loginStatusBarStyle
	//}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
		if #available(iOS 13.0, *) {
			self.navigationItem.scrollEdgeAppearance = self.navigationController?.navigationBar.standardAppearance
		}
	}
	
	func showHUD() {
		self.view.window?.isUserInteractionEnabled	= false
		activityMessage.alpha	= 0.0
		activityIndicator.startAnimating()
	}
	
	func showHUD(_ message: String) {
		self.view.window?.isUserInteractionEnabled	= false
		activityMessage.text	= message
		activityMessage.alpha	= 1.0
		activityIndicator.startAnimating()
	}
	
	func dismissHUD() {
		activityIndicator.stopAnimating()
		activityMessage.alpha	= 0.0
		self.view.window?.isUserInteractionEnabled	= true
	}
	
	/*
	// MARK: - Navigation
	
	// In a storyboard-based application, you will often want to do a little preparation before navigation
	override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
	// Get the new view controller using segue.destination.
	// Pass the selected object to the new view controller.
	}
	*/
	
	// MARK: Single Action Alert
	func noActionAlert(_ title: String, message: String, completionHandler: ((UIAlertAction) -> Void)? = nil) {
		let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
		let okAction = UIAlertAction(title: "OK", style: .cancel, handler: completionHandler)
		
		alert.addAction(okAction)
		present(alert, animated: true, completion: nil)
	}

}
