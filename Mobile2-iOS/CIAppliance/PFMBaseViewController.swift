//
//  PFMBaseViewController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 5/10/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

protocol PFMBaseViewController {
	
	var rootViewController: PFMRootViewController? {get}

	/**
	A delegate to submit the actual result
	*/
	var resultsDelegate: PFMResultsDelegate? {get}
}

extension PFMBaseViewController where Self: UIViewController {

	var rootViewController: PFMRootViewController? {
		
		return (navigationController as? PFMRootViewController)
	}
	
	var resultsDelegate: PFMResultsDelegate? {

		return rootViewController?.resultsDelegate
	}
}
