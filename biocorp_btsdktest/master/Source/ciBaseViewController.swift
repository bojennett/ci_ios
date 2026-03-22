//
//  wvBaseViewController.swift
//  ios-sdk-test
//
//  Created by Joseph A. Bennett on 7/3/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import UIKit

class ciBaseViewController: UIViewController {
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		self.navigationController?.navigationBar.prefersLargeTitles	= true
		self.setNeedsStatusBarAppearanceUpdate()
	}
		
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
		if #available(iOS 13.0, *) {
			self.navigationItem.scrollEdgeAppearance = self.navigationController?.navigationBar.standardAppearance
		}
	}
			
	// MARK: Single Action Alert
	func noActionAlert(_ title: String, message: String, completionHandler: ((UIAlertAction) -> Void)? = nil) {
		let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
		let okAction = UIAlertAction(title: "OK", style: .cancel, handler: completionHandler)
		
		alert.addAction(okAction)
		present(alert, animated: true, completion: nil)
	}

}
