//
//  RestorableNavigationController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/15/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class RestorableNavigationController: UINavigationController {

	/*
	We have to override these initializers in order to make them available - initializers in Swift are not inherited by default
	*/
	override init(rootViewController: UIViewController) {
		super.init(rootViewController: rootViewController)
	}
	
	required init?(coder: NSCoder) {
		super.init(coder: coder)
	}
	
	override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: NSBundle?) {

		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		navigationBarHidden = true
		
		/*
		Enable the State Restoration
		*/
		restorationIdentifier = "RestorableViewController"
	}
}
