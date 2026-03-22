//
//  PFMRootViewController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 5/10/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


@objc protocol PFMResultsDelegate: class {
	
	func peakFlowViewController(peakFlowViewController: PFMRootViewController, didCaptureResultWithPef pef: Int, fev: Float, fvc: Float, ratio: Float, onDate date: NSDate)
	func peakFlowViewControllerDidCancel(peakFlowViewController: PFMRootViewController)
}


class PFMRootViewController: UINavigationController {
	
	weak var resultsDelegate: PFMResultsDelegate?
}
